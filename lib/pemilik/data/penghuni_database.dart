import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'kosan_data.dart';

class PenghuniDatabase {
  PenghuniDatabase._();

  static final PenghuniDatabase instance = PenghuniDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    _database = await openDatabase(
      p.join(dbPath, 'kosanhub.db'),
      version: 3,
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
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('CREATE TABLE kos (id TEXT PRIMARY KEY, nama TEXT NOT NULL, alamat TEXT NOT NULL, jumlah_kamar INTEGER NOT NULL, aktif INTEGER NOT NULL DEFAULT 1)');
          for (final kos in daftarKos) {
            await db.insert('kos', {'id': kos.id, 'nama': kos.nama, 'alamat': kos.alamat, 'jumlah_kamar': kos.jumlahKamar, 'aktif': kos.aktif ? 1 : 0});
          }
        }
        if (oldVersion < 3) await db.execute("ALTER TABLE kos ADD COLUMN status TEXT NOT NULL DEFAULT 'Aktif'");
      },
    );
    return _database!;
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
  }

  Future<List<DataKos>> getKos() async {
    final rows = await (await database).query('kos', orderBy: 'rowid DESC');
    return rows.map((row) => DataKos(id: row['id'] as String, nama: row['nama'] as String, alamat: row['alamat'] as String, jumlahKamar: row['jumlah_kamar'] as int, aktif: (row['aktif'] as int) == 1, status: row['status'] as String?, warna: const [Color(0xFFB7D7F5), Color(0xFFE8F2FF)])).toList();
  }

  Future<void> tambahKos(DataKos kos) async {
    await (await database).insert('kos', {'id': kos.id, 'nama': kos.nama, 'alamat': kos.alamat, 'jumlah_kamar': kos.jumlahKamar, 'aktif': kos.aktif ? 1 : 0, 'status': kos.statusTampilan});
  }

  Future<void> updateKos(DataKos kos) async {
    await (await database).update('kos', {
      'nama': kos.nama,
      'alamat': kos.alamat,
      'jumlah_kamar': kos.jumlahKamar,
      'aktif': kos.aktif ? 1 : 0,
      'status': kos.statusTampilan,
    }, where: 'id = ?', whereArgs: [kos.id]);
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
