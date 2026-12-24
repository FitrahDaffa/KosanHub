import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'kosan_data.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  Database? _database;
  Map<String, Object?>? currentAccount;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    _database = await openDatabase(
      p.join(dbPath, 'kosanhub.db'),
      version: 7,
      onCreate: (db, version) async {
        await db.execute("CREATE TABLE kos (id TEXT PRIMARY KEY, nama TEXT NOT NULL, alamat TEXT NOT NULL, jumlah_kamar INTEGER NOT NULL, aktif INTEGER NOT NULL DEFAULT 1, status TEXT NOT NULL DEFAULT 'Aktif')");
        await db.execute('''
          CREATE TABLE penghuni (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            id_kos TEXT NOT NULL,
            kamar TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'Aktif'
          )
        ''');
        for (final kos in daftarKos) {
          await db.insert('kos', {'id': kos.id, 'nama': kos.nama, 'alamat': kos.alamat, 'jumlah_kamar': kos.jumlahKamar, 'aktif': kos.aktif ? 1 : 0, 'status': kos.statusTampilan});
        }
        await _createAccountsTable(db);
        await _createGroupMessagesTable(db);
        await _createNotificationPreferencesTable(db);
        await _createNotificationsTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('CREATE TABLE kos (id TEXT PRIMARY KEY, nama TEXT NOT NULL, alamat TEXT NOT NULL, jumlah_kamar INTEGER NOT NULL, aktif INTEGER NOT NULL DEFAULT 1)');
          for (final kos in daftarKos) {
            await db.insert('kos', {'id': kos.id, 'nama': kos.nama, 'alamat': kos.alamat, 'jumlah_kamar': kos.jumlahKamar, 'aktif': kos.aktif ? 1 : 0});
          }
        }
        if (oldVersion < 3) await db.execute("ALTER TABLE kos ADD COLUMN status TEXT NOT NULL DEFAULT 'Aktif'");
        if (oldVersion < 4) await _createAccountsTable(db);
        if (oldVersion < 5) await _createGroupMessagesTable(db);
        if (oldVersion < 6) await _createNotificationPreferencesTable(db);
        if (oldVersion < 7) await _createNotificationsTable(db);
      },
    );
    return _database!;
  }

  Future<void> _createAccountsTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        phone TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        role TEXT NOT NULL CHECK (role IN ('pemilik', 'pencari')),
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  Future<void> _createGroupMessagesTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE group_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kos_id TEXT NOT NULL,
        sender TEXT NOT NULL,
        message TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  Future<void> _createNotificationPreferencesTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE notification_preferences (
        account_id INTEGER NOT NULL,
        preference_key TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        PRIMARY KEY (account_id, preference_key)
      )
    ''');
  }

  Future<void> _createNotificationsTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        account_id INTEGER NOT NULL,
        category TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        is_read INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  String _newPasswordSalt() => base64Url.encode(
        List<int>.generate(16, (_) => Random.secure().nextInt(256)),
      );

  String _hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<bool> daftarAkun({
    required String nama,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final db = await database;
    final emailNormalized = email.trim().toLowerCase();
    final phoneNormalized = phone.trim();
    final existing = await db.query(
      'accounts',
      columns: ['id'],
      where: 'email = ? COLLATE NOCASE OR phone = ?',
      whereArgs: [emailNormalized, phoneNormalized],
      limit: 1,
    );
    if (existing.isNotEmpty) return false;

    final salt = _newPasswordSalt();
    await db.insert('accounts', {
      'nama': nama.trim(),
      'email': emailNormalized,
      'phone': phoneNormalized,
      'password_hash': _hashPassword(password, salt),
      'password_salt': salt,
      'role': role,
    });
    return true;
  }

  Future<Map<String, Object?>?> masukAkun({
    required String identifier,
    required String password,
  }) async {
    final normalizedIdentifier = identifier.trim().toLowerCase();
    final rows = await (await database).query(
      'accounts',
      where: 'email = ? COLLATE NOCASE OR phone = ?',
      whereArgs: [normalizedIdentifier, identifier.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final account = Map<String, Object?>.from(rows.first);
    final salt = account['password_salt'] as String;
    if (account['password_hash'] != _hashPassword(password, salt)) return null;
    account.remove('password_hash');
    account.remove('password_salt');
    return account;
  }

  Future<bool> upgradeAkunMenjadiPemilik(int id) async {
    final updated = await (await database).update(
      'accounts',
      {'role': 'pemilik'},
      where: 'id = ? AND role = ?',
      whereArgs: [id, 'pencari'],
    );
    if (updated == 0) return false;
    if (currentAccount != null) currentAccount!['role'] = 'pemilik';
    return true;
  }

  Future<bool> gantiPassword({
    required int accountId,
    required String passwordLama,
    required String passwordBaru,
  }) async {
    final db = await database;
    final rows = await db.query(
      'accounts',
      columns: ['password_hash', 'password_salt'],
      where: 'id = ?',
      whereArgs: [accountId],
      limit: 1,
    );
    if (rows.isEmpty) return false;

    final current = rows.first;
    final currentSalt = current['password_salt'] as String;
    if (current['password_hash'] != _hashPassword(passwordLama, currentSalt)) {
      return false;
    }

    final newSalt = _newPasswordSalt();
    await db.update(
      'accounts',
      {
        'password_hash': _hashPassword(passwordBaru, newSalt),
        'password_salt': newSalt,
      },
      where: 'id = ?',
      whereArgs: [accountId],
    );
    return true;
  }

  Future<List<Map<String, Object?>>> getPesanGrup(String kosId) async {
    return (await database).query(
      'group_messages',
      where: 'kos_id = ?',
      whereArgs: [kosId],
      orderBy: 'id ASC',
    );
  }

  Future<void> kirimPesanGrup({
    required String kosId,
    required String sender,
    required String message,
  }) async {
    await (await database).insert('group_messages', {
      'kos_id': kosId,
      'sender': sender,
      'message': message.trim(),
    });
    await _addInAppNotification(
      category: 'chat_grup',
      title: 'Pesan grup terkirim',
      body: '$sender: ${message.trim()}',
    );
  }

  Future<Map<String, bool>> getNotificationPreferences(int accountId) async {
    final rows = await (await database).query(
      'notification_preferences',
      columns: ['preference_key', 'enabled'],
      where: 'account_id = ?',
      whereArgs: [accountId],
    );
    return {
      for (final row in rows)
        row['preference_key'] as String: (row['enabled'] as int) == 1,
    };
  }

  Future<void> setNotificationPreference({
    required int accountId,
    required String key,
    required bool enabled,
  }) async {
    await (await database).insert(
      'notification_preferences',
      {
        'account_id': accountId,
        'preference_key': key,
        'enabled': enabled ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<bool> _notificationEnabled(int accountId, String category) async {
    final db = await database;
    final rows = await db.query(
      'notification_preferences',
      columns: ['preference_key', 'enabled'],
      where: 'account_id = ? AND preference_key IN (?, ?)',
      whereArgs: [accountId, 'notifikasi_aktif', category],
    );
    for (final row in rows) {
      if ((row['enabled'] as int) == 0) return false;
    }
    return true;
  }

  Future<void> _addInAppNotification({
    required String category,
    required String title,
    required String body,
  }) async {
    final accountId = currentAccount?['id'] as int? ?? -1;
    if (!await _notificationEnabled(accountId, category)) return;
    await (await database).insert('notifications', {
      'account_id': accountId,
      'category': category,
      'title': title,
      'body': body,
    });
  }

  Future<List<Map<String, Object?>>> getNotifications() async {
    final accountId = currentAccount?['id'] as int? ?? -1;
    return (await database).query(
      'notifications',
      where: 'account_id = ?',
      whereArgs: [accountId],
      orderBy: 'id DESC',
    );
  }

  Future<void> markNotificationRead(int id) async {
    await (await database).update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<DataPenghuni>> getPenghuni({String? idKos}) async {
    final db = await database;
    // Ignore stale penghuni rows that point to a kos removed from the kos table.
    final rows = await db.rawQuery('''
      SELECT p.* FROM penghuni p
      INNER JOIN kos k ON k.id = p.id_kos
      ${idKos == null ? '' : 'WHERE p.id_kos = ?'}
      ORDER BY p.nama COLLATE NOCASE
    ''', idKos == null ? const [] : [idKos]);
    return rows.map((row) => DataPenghuni(
      id: row['id'] as int,
      nama: row['nama'] as String,
      idKos: row['id_kos'] as String,
      kamar: row['kamar'] as String,
      status: row['status'] as String,
    )).toList();
  }

  Future<void> tambahPenghuni(DataPenghuni penghuni) async {
    final db = await database;
    await db.insert('penghuni', {
      'nama': penghuni.nama,
      'id_kos': penghuni.idKos,
      'kamar': penghuni.kamar,
      'status': penghuni.status,
    });
    await _addInAppNotification(
      category: 'penghuni_baru',
      title: 'Penghuni baru',
      body: '${penghuni.nama} ditambahkan ke daftar penghuni.',
    );
  }

  Future<List<DataKos>> getKos() async {
    final rows = await (await database).query('kos', orderBy: 'rowid DESC');
    return rows.map((row) => DataKos(id: row['id'] as String, nama: row['nama'] as String, alamat: row['alamat'] as String, jumlahKamar: row['jumlah_kamar'] as int, aktif: (row['aktif'] as int) == 1, status: row['status'] as String?, warna: const [Color(0xFFB7D7F5), Color(0xFFE8F2FF)])).toList();
  }

  Future<void> tambahKos(DataKos kos) async {
    await (await database).insert('kos', {'id': kos.id, 'nama': kos.nama, 'alamat': kos.alamat, 'jumlah_kamar': kos.jumlahKamar, 'aktif': kos.aktif ? 1 : 0, 'status': kos.statusTampilan});
    await _addInAppNotification(
      category: 'perubahan_kos',
      title: 'Kos ditambahkan',
      body: '${kos.nama} berhasil ditambahkan.',
    );
  }

  Future<void> updateKos(DataKos kos) async {
    await (await database).update('kos', {
      'nama': kos.nama,
      'alamat': kos.alamat,
      'jumlah_kamar': kos.jumlahKamar,
      'aktif': kos.aktif ? 1 : 0,
      'status': kos.statusTampilan,
    }, where: 'id = ?', whereArgs: [kos.id]);
    await _addInAppNotification(
      category: 'perubahan_kos',
      title: 'Data kos diperbarui',
      body: 'Informasi ${kos.nama} berhasil diperbarui.',
    );
  }

  Future<void> hapusPenghuni(int id) async {
    final db = await database;
    await db.delete('penghuni', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateStatus(int id, String status) async {
    final db = await database;
    await db.update(
      'penghuni',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
