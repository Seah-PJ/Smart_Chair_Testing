import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class AppDb {
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'smart_chair.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE posture_log(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp_ms INTEGER NOT NULL,
            occupied INTEGER NOT NULL,
            posture TEXT NOT NULL,
            confidence REAL NOT NULL,
            seat_avg REAL NOT NULL,
            lumbar_avg REAL NOT NULL,
            upper_back_avg REAL NOT NULL
          );
        ''');
      },
    );

    return _db!;
  }
}
