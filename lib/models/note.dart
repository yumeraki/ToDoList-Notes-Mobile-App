/// The core data model of the application.
///
/// A [Note] is a plain Dart object (a POJO / "entity") that represents a single
/// record in the `notes` SQLite table. Keeping the model independent of any
/// framework or database code is an important part of a clean architecture:
/// the model does not know *how* it is stored, only *what* it contains.
class Note {
  /// Primary key. It is nullable because a brand-new note created in the UI
  /// does not yet have an id — SQLite assigns the id only after it is inserted.
  final int? id;

  final String title;
  final String content;

  /// When the note was first created.
  final DateTime createdAt;

  /// When the note was last modified. Updated every time the user edits it.
  final DateTime updatedAt;

  /// Whether the user has pinned the note to the top of the list.
  final bool isPinned;

  const Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
  });

  /// Returns a copy of this note with the given fields replaced.
  ///
  /// Because [Note] is immutable (all fields are `final`), we never mutate an
  /// existing object. Instead, when the user edits a note we build a new one
  /// using [copyWith]. This makes state changes predictable and easy to debug.
  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  /// Converts this object into a `Map` that sqflite can write to the database.
  ///
  /// SQLite has no native boolean or DateTime type, so:
  ///  * `bool`   -> stored as INTEGER (1 = true, 0 = false)
  ///  * `DateTime` -> stored as TEXT in ISO-8601 format (sorts correctly and is
  ///                  human-readable).
  Map<String, Object?> toMap() {
    return {
      NoteFields.id: id,
      NoteFields.title: title,
      NoteFields.content: content,
      NoteFields.createdAt: createdAt.toIso8601String(),
      NoteFields.updatedAt: updatedAt.toIso8601String(),
      NoteFields.isPinned: isPinned ? 1 : 0,
    };
  }

  /// Re-creates a [Note] from a database row (the inverse of [toMap]).
  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map[NoteFields.id] as int?,
      title: map[NoteFields.title] as String,
      content: map[NoteFields.content] as String,
      createdAt: DateTime.parse(map[NoteFields.createdAt] as String),
      updatedAt: DateTime.parse(map[NoteFields.updatedAt] as String),
      isPinned: (map[NoteFields.isPinned] as int) == 1,
    );
  }
}

/// Column names and table name kept in one place.
///
/// Using constants instead of "magic strings" everywhere means a typo becomes a
/// compile-time problem in one location rather than a runtime crash scattered
/// across the app.
class NoteFields {
  static const String table = 'notes';

  static const String id = 'id';
  static const String title = 'title';
  static const String content = 'content';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String isPinned = 'is_pinned';

  /// Every column, useful for SELECT statements.
  static const List<String> values = [
    id,
    title,
    content,
    createdAt,
    updatedAt,
    isPinned,
  ];
}
