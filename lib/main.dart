import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/note_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Application entry point.
void main() {
  runApp(const NotesApp());
}

/// The root widget of the application.
///
/// Two important things happen here:
///  1. [ChangeNotifierProvider] creates a single [NoteProvider] and makes it
///     available to every screen below it. This is how state is shared across
///     the whole app without passing objects manually from screen to screen.
///  2. [MaterialApp] applies our light/dark themes and sets the first screen.
class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NoteProvider(),
      child: MaterialApp(
        title: 'My Notes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        // Follow the phone's system setting for light/dark automatically.
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}
