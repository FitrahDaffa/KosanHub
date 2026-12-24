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
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE penghuni (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            id_kos TEXT NOT NULL,
            kamar TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'Aktif'
          )
        ''');
      },
    );
    return _database!;
  }

  Future<List<DataPenghuni>> getPenghuni({String? idKos}) async {
    final db = await database;
    final rows = await db.query(
      'penghuni',
      where: idKos == null ? null : 'id_kos = ?',
      whereArgs: idKos == null ? null : [idKos],
      orderBy: 'nama COLLATE NOCASE',
    );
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

  Future<void> hapusPenghuni(int id) async {
    final db = await database;
    await db.delete('penghuni', where: 'id = ?', whereArgs: [id]);
  }
}
