import 'package:flutter/foundation.dart';

import '../data/note_repository.dart';
import '../models/note.dart';

/// Represents what the screen is currently doing, so the UI can show the right
/// thing (a spinner, the list, an error message, or an empty state).
enum NoteStatus { initial, loading, loaded, error }

/// The single source of truth for note data in the UI layer.
///
/// This is the **state-management** class. It extends [ChangeNotifier], which
/// means any widget that is listening (via a `Consumer` or `context.watch`)
/// automatically rebuilds whenever we call [notifyListeners]. The screens
/// therefore never hold their own copy of the data — they always read it from
/// here, which prevents the UI and the database from drifting out of sync.
///
/// Responsibilities:
///   * keep the in-memory list of notes,
///   * talk to the [NoteRepository] to persist changes,
///   * expose a filtered list when the user is searching,
///   * tell the UI when it is loading or has hit an error.
class NoteProvider extends ChangeNotifier {
  final NoteRepository _repository;

  NoteProvider({NoteRepository? repository})
      : _repository = repository ?? NoteRepository();

  // ----- Private state ------------------------------------------------------
  List<Note> _notes = [];
  String _searchQuery = '';
  NoteStatus _status = NoteStatus.initial;
  String? _errorMessage;

  // ----- Public, read-only getters -----------------------------------------
  NoteStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.isNotEmpty;

  /// The list the UI should render.
  ///
  /// When the user is searching we filter the in-memory list on every keystroke
  /// (case-insensitively). Filtering in memory is instant and gives a smoother
  /// experience than hitting the database on every character; the equivalent
  /// SQL search still exists in [NoteRepository.searchNotes] and is used by
  /// [searchInDatabase] below.
  List<Note> get notes {
    if (_searchQuery.isEmpty) return _notes;

    final lower = _searchQuery.toLowerCase();
    return _notes.where((note) {
      return note.title.toLowerCase().contains(lower) ||
          note.content.toLowerCase().contains(lower);
    }).toList();
  }

  /// Total number of notes, ignoring any active search filter.
  int get totalCount => _notes.length;

  // ---------------------------------------------------------------------------
  // READ
  // ---------------------------------------------------------------------------

  /// Loads all notes from the database. Called once when the home screen opens.
  Future<void> loadNotes() async {
    _setStatus(NoteStatus.loading);
    try {
      _notes = await _repository.readAllNotes();
      _setStatus(NoteStatus.loaded);
    } catch (e) {
      _errorMessage = 'Could not load your notes. Please try again.';
      _setStatus(NoteStatus.error);
    }
  }

  /// Demonstrates the database-level search. Replaces the in-memory list with
  /// the rows returned by the SQL `LIKE` query. Provided to show that the data
  /// layer fully supports searching even though the UI uses in-memory filtering
  /// for responsiveness.
  Future<void> searchInDatabase(String keyword) async {
    _setStatus(NoteStatus.loading);
    try {
      _notes = keyword.isEmpty
          ? await _repository.readAllNotes()
          : await _repository.searchNotes(keyword);
      _setStatus(NoteStatus.loaded);
    } catch (e) {
      _errorMessage = 'Search failed. Please try again.';
      _setStatus(NoteStatus.error);
    }
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------

  /// Creates a note from the title/content the user typed and refreshes the UI.
  Future<void> addNote({required String title, required String content}) async {
    final now = DateTime.now();
    final note = Note(
      title: title.trim(),
      content: content.trim(),
      createdAt: now,
      updatedAt: now,
    );

    try {
      final created = await _repository.createNote(note);
      // Insert at the top so the newest note is immediately visible, then
      // re-sort so any pinned notes stay above it.
      _notes.insert(0, created);
      _sortNotes();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not save the note.';
      _setStatus(NoteStatus.error);
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------

  /// Updates an existing note's title/content and stamps the modified time.
  Future<void> editNote({
    required Note original,
    required String title,
    required String content,
  }) async {
    final updated = original.copyWith(
      title: title.trim(),
      content: content.trim(),
      updatedAt: DateTime.now(),
    );

    await _persistUpdate(updated);
  }

  /// Toggles the pinned flag and re-sorts so pinned notes float to the top.
  Future<void> togglePin(Note note) async {
    final updated = note.copyWith(isPinned: !note.isPinned);
    await _persistUpdate(updated);
  }

  /// Shared helper used by both [editNote] and [togglePin].
  Future<void> _persistUpdate(Note updated) async {
    try {
      await _repository.updateNote(updated);
      final index = _notes.indexWhere((n) => n.id == updated.id);
      if (index != -1) {
        _notes[index] = updated;
        _sortNotes();
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Could not update the note.';
      _setStatus(NoteStatus.error);
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  /// Deletes a note. Returns the deleted note so the UI can offer an "Undo"
  /// action (which simply re-creates it).
  Future<Note?> deleteNote(int id) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return null;

    final removed = _notes[index];
    try {
      await _repository.deleteNote(id);
      _notes.removeAt(index);
      notifyListeners();
      return removed;
    } catch (e) {
      _errorMessage = 'Could not delete the note.';
      _setStatus(NoteStatus.error);
      return null;
    }
  }

  /// Re-inserts a previously deleted note (used by the Undo snackbar).
  Future<void> restoreNote(Note note) async {
    try {
      // Re-create rather than re-insert the old id so the database stays the
      // owner of primary keys.
      final restored = await _repository.createNote(
        note.copyWith(id: null),
      );
      _notes.add(restored);
      _sortNotes();
      notifyListeners();
    } catch (_) {
      // If restore fails we simply do nothing; the note stays deleted.
    }
  }

  // ---------------------------------------------------------------------------
  // SEARCH (in-memory)
  // ---------------------------------------------------------------------------

  /// Updates the live search term. The [notes] getter reacts automatically.
  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Clears the search field.
  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  void _sortNotes() {
    _notes.sort((a, b) {
      // Pinned notes first.
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      // Then most-recently-updated first.
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  void _setStatus(NoteStatus status) {
    _status = status;
    if (status != NoteStatus.error) _errorMessage = null;
    notifyListeners();
  }
}
