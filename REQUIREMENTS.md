# WordBlitz — App Requirements

> Vocabulary flashcard app: import word sets, learn passively through notifications and home screen widget.

---

## 1. Overview

WordBlitz is a cross-platform (Flutter) Android app that helps users learn vocabulary by passively showing word pairs (term + translation) throughout their day. It is language-agnostic — not limited to German — and supports multiple import formats.

| `.apkg` | ~~Anki decks~~ | ~~SQLite-based, extract and parse~~ |

## 2. Tech Stack

| Layer | Choice |
|---|---|
| Framework | Flutter (Dart) |
| Local database | SQLite via `drift` package |
| Background tasks | `workmanager` |
| Notifications | `flutter_local_notifications` |
| Home screen widget | `home_widget` + native Android `AppWidgetProvider` (Kotlin) |
| Text-to-speech | `flutter_tts` |
| Spaced repetition | SM-2 algorithm (custom implementation) |

---

│   │       <!-- anki_importer.dart removed -->

The app supports importing vocabulary sets from the following formats:

| Format | Source | Notes |
|---|---|---|
| `.txt` tab-separated | Quizlet export (default) | Term `\t` Definition |
| `.txt` comma-separated | Quizlet export (custom separator) | |
| `.csv` | Quizlet / Excel / Google Sheets | |
| `.apkg` | Anki decks | SQLite-based, extract and parse |
| Clipboard paste | Quizlet copy-text | User pastes raw text, app detects separator |
| Manual entry | In-app | Add word pairs manually |
| `.pdf` | Quizlet print-to-PDF | Best-effort text extraction, warn user |

### Quizlet CSV export instructions (shown inside app)
1. Open your Quizlet set
2. Click `···` → Export
3. Choose "Tab between terms, Newline between rows"
4. Save the file and import into WordBlitz

---

## 4. Study Mode

- Both sides of the card (term + translation) are shown **simultaneously** — no flip needed
- Cards are served in **spaced repetition** order (SM-2): harder/newer words appear more often
- User taps **Next** to advance to the next word
- User can tap **Prev** to go back
- Progress indicator shown: e.g. `12 / 45`
- Each card has a 🔊 **TTS button** to hear the term pronounced aloud

---

## 5. Word Delivery Modes

### 5.1 Push Notifications
- Scheduled throughout the day (default: every 30 min, between 08:00–22:00)
- Notification body shows: term + translation
- Tapping the notification opens the app at that word
- Configurable: interval and active hours in Settings

### 5.2 Home Screen Widget
- Displays current word pair (term + translation) directly on the Android home screen
- Updates on **phone unlock** (via `ACTION_USER_PRESENT` broadcast receiver)
- Also updates on a periodic schedule (every hour fallback)
- Widget layout: term (large), translation (smaller), set name (caption)

### 5.3 Manual / In-App Browsing
- User can open the app anytime and browse words freely
- Same spaced repetition queue used across all modes

---

## 6. Screens

### 6.1 Home Screen
- Shows current word card (term + translation + TTS button)
- Prev / Next navigation
- Progress counter
- Set selector dropdown (filter by imported set)

### 6.2 Import Screen
- File picker (`.txt`, `.csv`, `.apkg`, `.pdf`)
- Clipboard paste option
- Manual entry form (term + translation + set name)
- Preview parsed words before confirming import
- Error feedback for unrecognised formats

### 6.3 Sets Screen
- List of all imported sets
- Set name, word count, date imported
- Delete set option
- Tap set → filter study session to that set only

### 6.4 Settings Screen
- Notification toggle (on/off)
- Notification interval (15 min / 30 min / 1 hour / custom)
- Active hours (start time – end time)
- Home screen widget toggle
- TTS language selector
- TTS speed slider
- Theme (light / dark / system)

---

## 7. Spaced Repetition (SM-2)

- Each word pair stores: `ease_factor`, `interval`, `repetitions`, `next_review_date`
- On each delivery: word is marked as shown; user can optionally rate recall (easy / hard) — or auto-advance after N seconds
- Words due for review are prioritised; unseen words come next; recently seen come last
- Shared queue used across notification, widget, and manual modes

---

## 8. Project Structure

```
wordblitz/
├── lib/
│   ├── main.dart
│   ├── data/
│   │   ├── models/
│   │   │   └── word_pair.dart          # WordPair entity
│   │   ├── db/
│   │   │   └── database.dart           # drift DB + DAOs
│   │   └── importers/
│   │       ├── csv_importer.dart
│   │       ├── txt_importer.dart
│   │       ├── anki_importer.dart
│   │       ├── pdf_importer.dart
│   │       └── clipboard_importer.dart
│   ├── domain/
│   │   └── spaced_repetition.dart      # SM-2 algorithm
│   ├── services/
│   │   ├── notification_service.dart   # schedule + send notifications
│   │   └── widget_service.dart         # update home screen widget
│   └── ui/
│       ├── home/                       # study/flashcard screen
│       ├── import/                     # import screen
│       ├── sets/                       # sets management screen
│       └── settings/                   # settings screen
├── android/
│   └── app/src/main/
│       ├── kotlin/.../
│       │   ├── WordWidgetProvider.kt   # Android AppWidgetProvider
│       │   └── UnlockReceiver.kt       # ACTION_USER_PRESENT receiver
│       └── res/
│           └── layout/
│               └── word_widget.xml     # widget layout
└── .github/
    └── workflows/
        └── build.yml                   # GitHub Actions: build APK automatically
```

---

## 9. Build & Distribution

### Local build (Ubuntu)
```bash
sudo snap install flutter --classic
flutter doctor
cd wordblitz/
flutter pub get
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

### GitHub Actions (no local Flutter needed)
- Push to `main` → CI builds APK automatically
- Download from Actions tab as artifact

### Testing
```bash
flutter run -d chrome      # UI testing (no Android features)
flutter run                # emulator or USB-connected phone
```

---

## 10. Out of Scope (MVP)

- iOS build (Flutter supports it later with minimal changes)
- Quiz / multiple-choice mode
- User accounts / cloud sync
- Play Store publishing
- In-app purchases
