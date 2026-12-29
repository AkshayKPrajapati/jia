
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/diary.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _db;

  DBHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;

    final dbPath = await getDatabasesPath();

    _db = await openDatabase(
      join(dbPath, 'my_diary.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE diaries(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL,
            favorite INTEGER NOT NULL DEFAULT 0,
            imagePath TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE diaries ADD COLUMN imagePath TEXT',
          );
        }
      },
    );

    return _db!;
  }

  Future<int> insertDiary(Diary diary) async {
    final db = await database;
    return db.insert('diaries', diary.toMap());
  }

  Future<List<Diary>> getAllDiaries() async {
    final db = await database;
    final result = await db.query(
      'diaries',
      orderBy: 'date DESC',
    );

    return result.map((e) => Diary.fromMap(e)).toList();
  }

  Future<int> updateDiary(Diary diary) async {
    final db = await database;

    return db.update(
      'diaries',
      diary.toMap(),
      where: 'id = ?',
      whereArgs: [diary.id],
    );
  }

  Future<int> deleteDiary(int id) async {
    final db = await database;

    return db.delete(
      'diaries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Diary>> searchDiary(String query) async {
    final db = await database;

    final result = await db.query(
      'diaries',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'date DESC',
    );

    return result.map((e) => Diary.fromMap(e)).toList();
  }

  Future<List<Diary>> getFavorites() async {
    final db = await database;

    final result = await db.query(
      'diaries',
      where: 'favorite = ?',
      whereArgs: [1],
    );

    return result.map((e) => Diary.fromMap(e)).toList();
  }
}
