# WordBlitz

WordBlitz is a Flutter Android vocabulary flashcard app designed for passive and active learning through SM-2 spaced repetition, scheduled push notifications, an Android home screen widget, and text-to-speech pronunciation.

---

## Features

- **Study Mode (`Study` tab)**
  - Displays both the term and its translation together on each card.
  - Serves cards using an SM-2 spaced repetition algorithm (`easeFactor`, `interval`, `repetitions`, `nextReviewDate`) with Easy/Hard rating and Prev/Next navigation.
  - Filter cards by vocabulary set.
  - Built-in text-to-speech (`flutter_tts`) to hear terms pronounced aloud.
  - Tapping a vocabulary notification opens the app directly to that word.

- **Vocabulary Sets (`Sets` tab)**
  - View all imported vocabulary sets with word counts and manage/delete sets.

- **Flexible Import (`Import` tab)**
  - **Files**: `.txt` (tab-separated / Quizlet export), `.csv`, and `.pdf`.
  - **Clipboard**: Paste raw text with automatic separator detection.
  - **Bundled Sets**: Includes built-in German vocabulary sets in `wordblitz/assets/vocab/` (`Adjektiv`, `Adverbien`, `Fahren`, `Gym`, `Informatik`, `Learnship`, `Misc`, `Verben`, `Wohnung`, `der_Kopf`, `die_Lebensmittel`, `die_Stadt`, `german_verb-perfekt_sein`).

- **Periodic Notifications & Quiet Hours (`Settings` tab)**
  - Background delivery via `workmanager` + `flutter_local_notifications`.
  - **Samsung / One UI Exact Alarm Fallback**: On Samsung devices, `AlarmService` and native `AlarmReceiver.kt` chain `AlarmManager` exact alarms (`setExactAndAllowWhileIdle`) using a pre-cached batch of 20 words in `SharedPreferences` so notifications survive aggressive Doze restrictions (with automatic fallback to `workmanager` if `SCHEDULE_EXACT_ALARM` is not granted).
  - Configurable notification toggle, repeat interval (default: 15 minutes), active/quiet hours window (default: 07:00–23:45), and a Samsung optimization status indicator in Settings.

- **Android Home Screen Widget**
  - Native `AppWidgetProvider` (`WordWidgetProvider.kt`) displaying the current term and definition.
  - Automatically refreshes on phone unlock (`ACTION_USER_PRESENT` via `UnlockReceiver.kt`) and when background notifications fire.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart `>=3.0.0 <4.0.0`) |
| Local Database | SQLite via `drift` + `sqlite3_flutter_libs` |
| State Management | `provider` |
| Background Tasks | `workmanager` + Android `AlarmManager` (`AlarmService` / `AlarmReceiver` for Samsung devices) |
| Notifications | `flutter_local_notifications` |
| Home Screen Widget | `home_widget` + Android Kotlin (`WordWidgetProvider`, `UnlockReceiver`) |
| Text-to-Speech | `flutter_tts` |
| Importers | `file_picker`, `csv`, `syncfusion_flutter_pdf` |
| Preferences & Permissions | `shared_preferences`, `permission_handler` |

---

## Project Structure

```text
.
├── README.md
├── REQUIREMENTS.md                  # App specification and design notes
├── start_emulator.sh                # Helper script to boot AVD, build debug APK, and install
├── Adverbien.txt                    # Sample vocabulary file
└── wordblitz/                       # Flutter application root
    ├── pubspec.yaml
    ├── setup.sh                     # One-time dependency & Flutter doctor setup script
    ├── assets/
    │   └── vocab/                   # Bundled vocabulary .txt files
    ├── lib/
    │   ├── main.dart                # App entry point, Workmanager callbackDispatcher, MainShell
    │   ├── data/
    │   │   ├── db/                  # Drift database & generated code
    │   │   ├── importers/           # txt, csv, pdf, and clipboard importers
    │   │   └── models/              # Drift table definitions (VocabSets, WordPairs)
    │   ├── domain/
    │   │   └── spaced_repetition.dart  # SM-2 algorithm implementation
    │   ├── services/
    │   │   ├── alarm_service.dart      # Samsung exact-alarm fallback & word batch caching
    │   │   ├── notification_service.dart
    │   │   └── widget_service.dart
    │   └── ui/
    │       ├── home/                # Study flashcard screen
    │       ├── import/              # Import screen
    │       ├── sets/                # Sets management screen
    │       └── settings/            # Notification & schedule settings screen
    ├── android/
    │   └── app/src/main/
    │       ├── AndroidManifest.xml
    │       ├── kotlin/com/wordblitz/app/
    │       │   ├── AlarmReceiver.kt         # Exact alarm BroadcastReceiver (Samsung/Doze)
    │       │   ├── MainActivity.kt          # MethodChannel for com.wordblitz.app/alarm
    │       │   ├── UnlockReceiver.kt
    │       │   └── WordWidgetProvider.kt
    │       └── res/                 # Widget layout, drawables, and app icons
    ├── test/                        # Unit tests (importers, SM-2, notifications)
    └── integration_test/            # Integration tests
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `>=3.0.0 <4.0.0`)
- Android SDK / Android Studio (for Android builds and emulator)

### Setup

```bash
cd wordblitz
flutter pub get
```

Or run the included setup script from `wordblitz/`:

```bash
bash setup.sh
```

### Running the App

```bash
cd wordblitz

# Run on a connected Android device or emulator
flutter run

# Run in Chrome (UI only; Android notifications and home screen widget are unavailable)
flutter run -d chrome
```

### Building an Android APK

```bash
cd wordblitz
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## Testing

Unit tests are located in `wordblitz/test/` (covering importers, SM-2 spaced repetition, notification quiet hours, and notification tap handling):

```bash
cd wordblitz
flutter test
```
