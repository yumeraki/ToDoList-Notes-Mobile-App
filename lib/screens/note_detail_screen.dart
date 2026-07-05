import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../providers/note_provider.dart';
import '../utils/date_formatter.dart';
import 'add_edit_note_screen.dart';

/// The "Read" screen: shows the full content of one note and offers Edit and
/// Delete actions. This completes the CRUD set from the user's point of view
/// (Create + Edit live in [AddEditNoteScreen], Read + Delete live here).
class NoteDetailScreen extends StatelessWidget {
  final int noteId;

  const NoteDetailScreen({super.key, required this.noteId});

  Future<void> _confirmAndDelete(BuildContext context, Note note) async {
    // Always confirm destructive actions — deleting without asking is poor UX.
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) return;

    final provider = context.read<NoteProvider>();
    final deleted = await provider.deleteNote(note.id!);

    if (!context.mounted) return;
    Navigator.of(context).pop(); // leave the detail screen

    // Offer an Undo so an accidental delete is recoverable.
    if (deleted != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Note deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => provider.restoreNote(deleted),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // We read the note straight from the provider by id and rebuild whenever it
    // changes (for example after an edit), so the screen always shows fresh data.
    return Consumer<NoteProvider>(
      builder: (context, provider, _) {
        Note? note;
        for (final n in provider.notes) {
          if (n.id == noteId) {
            note = n;
            break;
          }
        }

        // If the note was deleted while we were looking at it, leave gracefully.
        if (note == null) {
          return const Scaffold(
            body: Center(child: Text('Note not found')),
          );
        }

        final currentNote = note;

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                icon: Icon(
                  currentNote.isPinned
                      ? Icons.push_pin
                      : Icons.push_pin_outlined,
                ),
                tooltip: currentNote.isPinned ? 'Unpin' : 'Pin',
                onPressed: () => provider.togglePin(currentNote),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AddEditNoteScreen(note: currentNote),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete',
                onPressed: () => _confirmAndDelete(context, currentNote),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                currentNote.title.isEmpty ? 'Untitled' : currentNote.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Last edited ${DateFormatter.full(currentNote.updatedAt)}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Divider(height: 32),
              SelectableText(
                currentNote.content.isEmpty
                    ? 'This note has no content.'
                    : currentNote.content,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
            ],
          ),
        );
      },
    );
  }
}
