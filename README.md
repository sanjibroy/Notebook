# Floatbook

> Not just a notebook — a **Floatbook**. It floats on your screen, always.

A lightweight floating desktop notes app built with Flutter for Windows. Stays pinned to the top-right corner of your screen — always on top, always visible, always ready — perfect for storing commands, snippets, and quick notes without ever switching windows.

## Features

- **Always on top** — floats in the top-right corner of your desktop
- **Tags & Tabs** — categorize notes with tags, browse them as tabs
- **Search** — instant search across title, content, and tags
- **Edit & Delete** — modify any note with a tracked modified date
- **Copy button** — one-click copy note content to clipboard
- **Created & Modified timestamps** — know exactly when each note was added or changed
- **System tray** — hide the window and restore it anytime from the system tray icon
- **Draggable** — drag the window anywhere on screen
- **Persistent storage** — notes saved locally, survive restarts

## Screenshots

> Add screenshots here

## Requirements

- Windows 10 / 11
- Flutter 3.16+

## Getting Started

### Run from source

```bash
git clone https://github.com/YOUR_USERNAME/notebook.git
cd notebook
flutter pub get
flutter run -d windows
```

### Build release executable

```bash
flutter build windows --release
```

The executable will be at:
```
build\windows\x64\runner\Release\notebook.exe
```

## Project Structure

```
lib/
├── main.dart                  # App entry, window & tray setup
├── models/
│   └── note.dart              # Note data model
├── screens/
│   └── home_screen.dart       # Main UI screen
├── services/
│   └── storage_service.dart   # Local persistence (shared_preferences)
└── widgets/
    ├── note_card.dart         # Individual note card widget
    └── note_form_dialog.dart  # Add / edit note dialog
```

## Usage

| Action | How |
|---|---|
| Add a note | Click the **+** button (bottom right) |
| Edit a note | Click the **pencil** icon on a note card |
| Delete a note | Click the **trash** icon on a note card |
| Copy content | Click the **copy** icon on a note card |
| Filter by tag | Click a tab at the top |
| Search | Type in the search bar |
| Hide window | Click **—** in the title bar |
| Restore window | Click the tray icon or right-click → Show |
| Quit | Right-click tray icon → Quit |

## Dependencies

| Package | Purpose |
|---|---|
| `window_manager` | Always-on-top, window control, dragging |
| `tray_manager` | System tray icon and menu |
| `screen_retriever` | Detect screen size for positioning |
| `shared_preferences` | Local note storage |
| `uuid` | Unique note IDs |
| `intl` | Date formatting |

## License

MIT
