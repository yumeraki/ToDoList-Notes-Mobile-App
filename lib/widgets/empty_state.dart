import 'package:flutter/material.dart';

/// A friendly placeholder shown when the list has nothing to display.
///
/// Good apps never show a blank white screen. An "empty state" tells the user
/// what is going on and what to do next, which is an important UX best practice.
/// This single widget is reused for two situations: a brand-new app with no
/// notes yet, and a search that returned no matches.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  /// Convenience constructor for the "no notes at all yet" case.
  factory EmptyState.noNotes() {
    return const EmptyState(
      icon: Icons.note_add_outlined,
      title: 'No notes yet',
      message: 'Tap the + button to create your first note.',
    );
  }

  /// Convenience constructor for the "search found nothing" case.
  factory EmptyState.noSearchResults(String query) {
    return EmptyState(
      icon: Icons.search_off,
      title: 'No matches found',
      message: 'No notes match "$query". Try a different keyword.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 48,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
