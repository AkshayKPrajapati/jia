import 'package:jia/utils/app_logger.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/diary.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();

  static Database? _db;

  DBHelper._init();

  // DATABASE GETTER

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      AppLogger.debug('Using existing database connection');
      return _db!;
    }

    AppLogger.info('Initializing database...');

    try {
      _db = await _initDB();

      AppLogger.success('Database connection established');

      return _db!;
    } catch (e, stackTrace) {
      AppLogger.error('Database initialization failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // INITIALIZE DATABASE

  Future<Database> _initDB() async {
    try {
      final dbPath = await getDatabasesPath();

      final path = join(dbPath, 'my_diary.db');

      AppLogger.info('Database path: $path');
      AppLogger.info('Opening my_diary.db');

      final db = await openDatabase(
        path,
        version: 2,

        onCreate: (db, version) async {
          AppLogger.info('Creating diaries table...');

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

          AppLogger.success('Diaries table created successfully');
        },

        onUpgrade: (db, oldVersion, newVersion) async {
          AppLogger.warning('Database migration: $oldVersion -> $newVersion');

          if (oldVersion < 2) {
            await db.execute('ALTER TABLE diaries ADD COLUMN imagePath TEXT');

            AppLogger.success('imagePath column added successfully');
          }
        },

        onOpen: (db) {
          AppLogger.success('SQLite database opened');
        },
      );

      return db;
    } catch (e, stackTrace) {
      AppLogger.error('Database opening error: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // INSERT DIARY

  Future<int> insertDiary(Diary diary) async {
    AppLogger.info('Inserting diary: ${diary.title}');

    try {
      final db = await database;

      final id = await db.insert('diaries', diary.toMap());

      AppLogger.success('Diary inserted successfully. ID: $id');

      return id;
    } catch (e, stackTrace) {
      AppLogger.error('Insert diary failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // GET ALL DIARIES

  Future<List<Diary>> getAllDiaries() async {
    AppLogger.info('Fetching all diaries...');

    try {
      final db = await database;

      final result = await db.query('diaries', orderBy: 'date DESC');

      final diaries = result.map((e) => Diary.fromMap(e)).toList();

      AppLogger.success('Fetched ${diaries.length} diary entries');

      return diaries;
    } catch (e, stackTrace) {
      AppLogger.error('Fetch diaries failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // UPDATE DIARY

  Future<int> updateDiary(Diary diary) async {
    AppLogger.info('Updating diary ID: ${diary.id}');

    try {
      final db = await database;

      final count = await db.update(
        'diaries',
        diary.toMap(),
        where: 'id = ?',
        whereArgs: [diary.id],
      );

      if (count > 0) {
        AppLogger.success('Diary updated. ID: ${diary.id}');
      } else {
        AppLogger.warning('Diary not found. ID: ${diary.id}');
      }

      return count;
    } catch (e, stackTrace) {
      AppLogger.error('Update diary failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // DELETE DIARY

  Future<int> deleteDiary(int id) async {
    AppLogger.info('Deleting diary ID: $id');

    try {
      final db = await database;

      final count = await db.delete(
        'diaries',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (count > 0) {
        AppLogger.success('Diary deleted. ID: $id');
      } else {
        AppLogger.warning('Diary not found for deletion. ID: $id');
      }

      return count;
    } catch (e, stackTrace) {
      AppLogger.error('Delete diary failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // SEARCH DIARY

  Future<List<Diary>> searchDiary(String query) async {
    AppLogger.info('Searching diary: $query');

    try {
      final db = await database;

      final result = await db.query(
        'diaries',
        where: 'title LIKE ? OR content LIKE ? OR category LIKE ?',
        whereArgs: ['%$query%', '%$query%', '%$query%'],
        orderBy: 'date DESC',
      );

      final diaries = result.map((e) => Diary.fromMap(e)).toList();

      if (diaries.isNotEmpty) {
        AppLogger.success('Search completed. Found ${diaries.length} entries');
      } else {
        AppLogger.warning('No diary entries found for: $query');
      }

      return diaries;
    } catch (e, stackTrace) {
      AppLogger.error('Search diary failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // GET FAVORITES

  Future<List<Diary>> getFavorites() async {
    AppLogger.info('Fetching favorite diaries...');

    try {
      final db = await database;

      final result = await db.query(
        'diaries',
        where: 'favorite = ?',
        whereArgs: [1],
        orderBy: 'date DESC',
      );

      final diaries = result.map((e) => Diary.fromMap(e)).toList();

      AppLogger.success('Fetched ${diaries.length} favorite entries');

      return diaries;
    } catch (e, stackTrace) {
      AppLogger.error('Fetch favorites failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }

  // CLOSE DATABASE

  Future<void> closeDatabase() async {
    AppLogger.info('Closing database...');

    try {
      if (_db != null && _db!.isOpen) {
        await _db!.close();
        _db = null;

        AppLogger.success('Database closed successfully');
      } else {
        AppLogger.warning('Database is already closed');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Database close failed: $e');
      AppLogger.debug('$stackTrace');
      rethrow;
    }
  }
}
