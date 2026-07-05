# ToDo-List — Personal Notes App (Flutter + SQLite)

A cross-platform personal notes manager built with **Flutter** and a local
**SQLite** database (via `sqflite`). Users can **create, read, update, delete**
and **search** notes, all stored offline on the device.

> Mobile Application Development — Coursework 1, Part A.

---

## Features

- Create notes with a title and body
- Read a note in a clean full-screen view
- Edit / update an existing note
- Delete a note (with an **Undo** option)
- Live **search** across title and content
- **Pin** important notes to the top
- Automatic **light / dark** theme
- All data persisted locally in SQLite — works fully **offline**

---

## Architecture (layered / clean architecture)

```
UI (screens + widgets)
        │  reads/writes via
        ▼
State management (NoteProvider — ChangeNotifier)
        │  calls
        ▼
Repository (NoteRepository)  ← single gateway to data
        │  uses
        ▼
Database (DatabaseHelper → SQLite / sqflite)
        │  maps rows to/from
        ▼
Model (Note)
```

Each layer has one job and depends only on the layer beneath it. Swapping the
database would only affect `NoteRepository` and `DatabaseHelper`.

### Folder structure

```
lib/
├── main.dart                     # App entry point + Provider setup
├── models/
│   └── note.dart                 # Note entity + column names
├── data/
│   ├── database_helper.dart      # Opens SQLite, creates schema (singleton)
│   └── note_repository.dart      # All CRUD + search SQL
├── providers/
│   └── note_provider.dart        # ChangeNotifier state management
├── screens/
│   ├── home_screen.dart          # List + search + FAB
│   ├── add_edit_note_screen.dart # Create & edit form
│   └── note_detail_screen.dart   # Read + delete
├── widgets/
│   ├── note_card.dart            # Single note tile
│   └── empty_state.dart          # Empty / no-results view
├── theme/
│   └── app_theme.dart            # Material 3 light & dark themes
└── utils/
    └── date_formatter.dart       # Friendly date formatting
```

---

## How to run

Requires the **Flutter SDK** (3.3+). Check your setup with `flutter doctor`.

> **First-time setup — important.** This archive contains the source
> (`lib/`, `test/`, `pubspec.yaml`). To get the Android/iOS build folders,
> open the project folder in a terminal and run **`flutter create .`** once
> (the dot means "in this folder"). This regenerates the `android/`, `ios/`
> and other platform scaffolding **without touching** the code in `lib/`.
> Alternatively, run `flutter create todo_notes_app` to make a fresh project,
> then copy this `lib/`, `pubspec.yaml` and `test/` folder over the new one.

```bash
# 0. One time only: generate the platform folders (see note above)
flutter create .

# 1. Get the packages
flutter pub get

# 2. Run on a connected device or emulator
flutter run

# 3. Run the unit tests
flutter test
```

## How to build the release APK (for submission)

```bash
flutter build apk --release
```

The APK will be created at:

```
build/app/outputs/flutter-apk/app-release.apk
```

Share that file as required by the brief.

---

## Third-party libraries

| Package         | Purpose                                            |
|-----------------|----------------------------------------------------|
| `sqflite`       | Embedded SQLite database (local persistence)       |
| `path`          | Builds a safe database file path                   |
| `path_provider` | Finds the correct storage directory per platform   |
| `provider`      | State management (shares `NoteProvider`)           |
| `intl`          | Locale-aware date formatting                       |
| `flutter_lints` | Recommended static-analysis lint rules (dev only)  |

---

## Note

This project was prepared as a learning reference. Build it, run it, and take
your own screenshots / demo video before submitting, and include the
"Acknowledgement of AI Contribution" section required by the coursework brief.
