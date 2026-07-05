import 'package:sqflite/sqflite.dart';

import '../models/note.dart';
import 'database_helper.dart';

/// The single gateway between the rest of the app and the notes table.
///
/// This is the "Repository" layer. The UI and the state-management layer never
/// touch SQL directly — they call clear, intention-revealing methods such as
/// [createNote] or [searchNotes]. If we ever swapped SQLite for a REST API or a
/// different database, only this one file would change; the screens would not.
///
/// Every method maps directly onto one of the four CRUD operations:
///   * **C**reate -> [createNote]
///   * **R**ead   -> [readAllNotes], [readNote], [searchNotes]
///   * **U**pdate -> [updateNote]
///   * **D**elete -> [deleteNote]
class NoteRepository {
  final DatabaseHelper _dbHelper;

  /// The database helper is injected (passed in) rather than created inside.
  /// This is "dependency injection" and it makes the repository easy to test
  /// with a fake database. It defaults to the shared singleton for convenience.
  NoteRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------

  /// Inserts a new note and returns the same note with its database-assigned id.
  Future<Note> createNote(Note note) async {
    final db = await _dbHelper.database;
    // db.insert returns the auto-generated primary key.
    final id = await db.insert(NoteFields.table, note.toMap());
    return note.copyWith(id: id);
  }

  // ---------------------------------------------------------------------------
  // READ
  // ---------------------------------------------------------------------------

  /// Returns every note, pinned ones first, then newest-updated first.
  Future<List<Note>> readAllNotes() async {
    final db = await _dbHelper.database;

    // ORDER BY is done in SQL (not in Dart) because the database is far more
    // efficient at sorting than iterating in application code.
    final orderBy =
        '${NoteFields.isPinned} DESC, ${NoteFields.updatedAt} DESC';

    final result = await db.query(NoteFields.table, orderBy: orderBy);
    return result.map(Note.fromMap).toList();
  }

  /// Returns a single note by id, or `null` if it does not exist.
  Future<Note?> readNote(int id) async {
    final db = await _dbHelper.database;

    final maps = await db.query(
      NoteFields.table,
      columns: NoteFields.values,
      where: '${NoteFields.id} = ?', // parameterised to prevent SQL injection
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Note.fromMap(maps.first);
  }

  /// Full-text-style search across both the title and the content columns.
  ///
  /// Uses a parameterised `LIKE` query so the user's input can never break the
  /// SQL statement. The `%` wildcards match the keyword anywhere in the text,
  /// and `COLLATE NOCASE` makes the search case-insensitive.
  Future<List<Note>> searchNotes(String keyword) async {
    final db = await _dbHelper.database;
    final term = '%$keyword%';

    final result = await db.query(
      NoteFields.table,
      where:
          '(${NoteFields.title} LIKE ? OR ${NoteFields.content} LIKE ?) COLLATE NOCASE',
      whereArgs: [term, term],
      orderBy: '${NoteFields.isPinned} DESC, ${NoteFields.updatedAt} DESC',
    );

    return result.map(Note.fromMap).toList();
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------

  /// Saves changes to an existing note. Returns the number of rows affected
  /// (1 on success).
  Future<int> updateNote(Note note) async {
    final db = await _dbHelper.database;

    return db.update(
      NoteFields.table,
      note.toMap(),
      where: '${NoteFields.id} = ?',
      whereArgs: [note.id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  /// Permanently removes a note. Returns the number of rows deleted.
  Future<int> deleteNote(int id) async {
    final db = await _dbHelper.database;

    return db.delete(
      NoteFields.table,
      where: '${NoteFields.id} = ?',
      whereArgs: [id],
    );
  }
}
