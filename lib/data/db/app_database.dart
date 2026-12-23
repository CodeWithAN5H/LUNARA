import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite database for LUNARA. All user content stays on the device.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const int _version = 1;
  Database? _db;

  Future<Database> open() async {
    if (_db != null && _db!.isOpen) return _db!;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'lunara.db');
    _db = await openDatabase(
      path,
      version: _version,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE saved_sessions (
        session_id TEXT PRIMARY KEY,
        saved_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT,
        seconds INTEGER NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        played_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE custom_sessions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        script TEXT NOT NULL,
        voice_id TEXT,
        speed REAL,
        ambience TEXT,
        music TEXT,
        background TEXT,
        duration_min INTEGER,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE imported_scripts (
        id TEXT PRIMARY KEY,
        title TEXT,
        file_name TEXT,
        original_path TEXT,
        extracted_text TEXT,
        segments INTEGER,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE personal_affirmations (
        id TEXT PRIMARY KEY,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE favourite_affirmations (
        id TEXT PRIMARY KEY,
        affirmation_id TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE gratitude_notes (
        id TEXT PRIMARY KEY,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE downloaded_voices (
        id TEXT PRIMARY KEY,
        downloaded_at INTEGER NOT NULL
      )
    ''');
    batch.execute('CREATE INDEX idx_history_played_at ON history(played_at DESC)');
    await batch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations add tables/columns here without deleting user data.
    if (oldVersion < 2) {
      // Reserved for version 2.
    }
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
