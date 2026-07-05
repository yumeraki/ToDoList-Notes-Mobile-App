import 'package:flutter_test/flutter_test.dart';
import 'package:todo_notes_app/models/note.dart';

void main() {
  group('Note model serialization', () {
    final created = DateTime(2026, 2, 14, 9, 30);
    final updated = DateTime(2026, 2, 14, 10, 0);

    test('toMap converts a Note into the correct database row', () {
      final note = Note(
        id: 1,
        title: 'Buy groceries',
        content: 'Milk, eggs, bread',
        createdAt: created,
        updatedAt: updated,
        isPinned: true,
      );

      final map = note.toMap();

      expect(map[NoteFields.id], 1);
      expect(map[NoteFields.title], 'Buy groceries');
      expect(map[NoteFields.content], 'Milk, eggs, bread');
      // DateTime is stored as an ISO-8601 string.
      expect(map[NoteFields.createdAt], created.toIso8601String());
      // bool is stored as 1 / 0.
      expect(map[NoteFields.isPinned], 1);
    });

    test('fromMap rebuilds an identical Note (round-trip)', () {
      final original = Note(
        id: 7,
        title: 'Meeting',
        content: 'Standup at 9am',
        createdAt: created,
        updatedAt: updated,
        isPinned: false,
      );

      // Convert to a row and back again.
      final restored = Note.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.content, original.content);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.isPinned, original.isPinned);
    });

    test('copyWith changes only the given field', () {
      final note = Note(
        title: 'Draft',
        content: 'Body',
        createdAt: created,
        updatedAt: updated,
      );

      final pinned = note.copyWith(isPinned: true);

      expect(pinned.isPinned, true);
      // Everything else is unchanged.
      expect(pinned.title, note.title);
      expect(pinned.content, note.content);
    });
  });
}
