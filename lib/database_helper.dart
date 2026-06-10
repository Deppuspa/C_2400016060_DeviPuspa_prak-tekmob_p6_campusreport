import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {

  static Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE laporan(
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            judul     TEXT,
            deskripsi TEXT,
            latitude  REAL,
            longitude REAL,
            foto_path TEXT,
            tanggal   TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insertLaporan(Map<String, dynamic> laporan) async {
    final db = await initDb();
    return await db.insert('laporan', laporan);
  }

  static Future<List<Map<String, dynamic>>> getAllLaporan() async {
    final db = await initDb();
    return await db.query('laporan', orderBy: 'id DESC');
  }

  static Future<void> deleteLaporan(int id) async {
    final db = await initDb();
    await db.delete(
      'laporan',
      where: 'id = ?',      
      whereArgs: [id],       
    );
  }
}