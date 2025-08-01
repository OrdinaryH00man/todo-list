import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'model.dart';

class DBHelper {
  static Database? _db;
  static const _dbName = 'kegiatan.db';
  static const _tableName = 'kegiatan';

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            deskripsi TEXT,
            createdAt TEXT NOT NULL,
            jadwal TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE $_tableName ADD COLUMN createdAt TEXT');
          await db.execute('ALTER TABLE $_tableName ADD COLUMN jadwal TEXT');
        }
      },
    );
  }

  Future<int> insertKegiatan(Kegiatan kegiatan) async {
    final db = await database;
    return await db.insert(
      _tableName,
      kegiatan.toMap(),
    );
  }

  Future<List<Kegiatan>> getKegiatan() async {
    final db = await database;
    final data = await db.query(
      _tableName,
      orderBy: 'createdAt DESC',
    );
    return data.map((item) => Kegiatan.fromMap(item)).toList();
  }

  Future<int> updateKegiatan(Kegiatan kegiatan) async {
    final db = await database;
    return await db.update(
      _tableName,
      kegiatan.toMap(),
      where: 'id = ?',
      whereArgs: [kegiatan.id],
    );
  }

  Future<int> deleteKegiatan(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
