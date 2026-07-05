import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../providers/note_provider.dart';

/// A single screen used for BOTH creating a new note and editing an existing
/// one. Reusing one form for both jobs avoids duplicated code — the only
/// difference is whether an existing [note] was passed in.
class AddEditNoteScreen extends StatefulWidget {
  /// If null we are creating a new note; otherwise we are editing this one.
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  /// True when editing.
  bool get isEditing => note != null;

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  // A GlobalKey lets us trigger validation on the whole form at once.
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    // Pre-fill the fields when editing; start blank when creating.
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    // Controllers must be disposed to avoid memory leaks.
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // Validate before touching the database.
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<NoteProvider>();
    final title = _titleController.text;
    final content = _contentController.text;

    if (widget.isEditing) {
      await provider.editNote(
        original: widget.note!,
        title: title,
        content: content,
      );
    } else {
      await provider.addNote(title: title, content: content);
    }

    // `mounted` guards against using the context after an await if the screen
    // was popped in the meantime — a common Flutter pitfall.
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit note' : 'New note'),
        actions: [
          // A clear, always-visible Save action.
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Save'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---- Title field ----
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                hintText: 'Title',
              ),
              // A note must have a title; this is the validation rule.
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // ---- Content field (grows as you type) ----
            TextFormField(
              controller: _contentController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: null, // unlimited lines
              minLines: 8,
              decoration: const InputDecoration(
                hintText: 'Start writing...',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
