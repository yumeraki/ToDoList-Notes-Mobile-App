import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

/// Manages the single shared connection to the SQLite database.
///
/// This class is responsible for exactly one thing: opening the database file
/// and creating the schema the first time the app runs. It deliberately does
/// NOT contain any "add/update/delete a note" logic — that lives in
/// `NoteRepository`. Separating the connection (infrastructure) from the
/// queries (data access) keeps each class small and focused.
///
/// It is implemented as a **singleton** so that the whole app shares one open
/// database connection instead of opening the file many times, which would be
/// wasteful and could cause "database is locked" errors.
class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  /// The one and only instance of this class.
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  /// Bump this number and add logic in [_onUpgrade] whenever the schema changes
  /// in a future release (e.g. adding a new column). This is how SQLite
  /// migrations are handled.
  static const int _databaseVersion = 1;
  static const String _databaseName = 'notes.db';

  /// Lazily opens (and caches) the database. The `await database` getter is the
  /// single entry point every other class uses to reach SQLite.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // getDatabasesPath() returns the correct, OS-specific writable directory on
    // both Android and iOS, so we never hard-code a file path.
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Runs only the first time the database file is created. Here we define the
  /// table schema.
  Future<void> _onCreate(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE ${NoteFields.table} (
        ${NoteFields.id} $idType,
        ${NoteFields.title} $textType,
        ${NoteFields.content} $textType,
        ${NoteFields.createdAt} $textType,
        ${NoteFields.updatedAt} $textType,
        ${NoteFields.isPinned} $intType DEFAULT 0
      )
    ''');
  }

  /// Placeholder for future schema migrations. Left intentionally empty for
  /// version 1 but documented so the upgrade path is obvious.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Example for a future version:
    // if (oldVersion < 2) {
    //   await db.execute('ALTER TABLE ${NoteFields.table} ADD COLUMN color TEXT');
    // }
  }

  /// Closes the connection. Useful in tests or when the app shuts down.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
