import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/note_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_card.dart';
import 'add_edit_note_screen.dart';
import 'note_detail_screen.dart';

/// The first screen the user sees. It shows the search bar, the list of notes,
/// and a button to add a new one. It listens to [NoteProvider] and rebuilds
/// automatically whenever the data changes.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load notes from the database once, after the first frame is built.
    // Using addPostFrameCallback avoids calling provider methods during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoteProvider>().loadNotes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNewNote() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddEditNoteScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewNote,
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(theme),
            Expanded(
              // Consumer rebuilds only this part of the tree when notes change.
              child: Consumer<NoteProvider>(
                builder: (context, provider, _) {
                  return _buildBody(provider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Consumer<NoteProvider>(
        builder: (context, provider, _) {
          return TextField(
            controller: _searchController,
            onChanged: provider.updateSearchQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search notes',
              prefixIcon: const Icon(Icons.search),
              // Show a clear (X) button only while there is text.
              suffixIcon: provider.isSearching
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        provider.clearSearch();
                        FocusScope.of(context).unfocus();
                      },
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(NoteProvider provider) {
    // 1. Loading spinner on first load.
    if (provider.status == NoteStatus.loading && provider.notes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Error message with a retry button.
    if (provider.status == NoteStatus.error) {
      return _buildError(provider);
    }

    final notes = provider.notes;

    // 3. Empty states (no notes yet, or no search matches).
    if (notes.isEmpty) {
      return provider.isSearching
          ? EmptyState.noSearchResults(provider.searchQuery)
          : EmptyState.noNotes();
    }

    // 4. The list of notes.
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: notes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteCard(
          note: note,
          onTogglePin: () => provider.togglePin(note),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NoteDetailScreen(noteId: note.id!),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildError(NoteProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(provider.errorMessage ?? 'Something went wrong'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => provider.loadNotes(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
