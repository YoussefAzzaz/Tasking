# AXIS (Flutter Application)

The unified cross-platform Flutter application powering **AXIS Mobile** (Android) and **AXIS Desktop Command Center** (Linux & Windows), with Flutter scaffolding available for iOS and macOS.

---

## Quick Start

### 1. Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel bundling Dart `^3.13.4`)
- **Android:** Android Studio, Android SDK (API 34+), Java 17+
- **Linux:** `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, `liblzma-dev`, `libgstreamer1.0-dev`, `libgstreamer-plugins-base1.0-dev`
- **Windows:** Visual Studio 2022 with "Desktop development with C++" workload

### 2. Configure Environment & Install Dependencies
```bash
cp .env.example .env
# Populate SUPABASE_URL, SUPABASE_ANON_KEY, and POWERSYNC_URL in .env
flutter pub get
```

### 3. Run in Development Mode
```bash
# Android
flutter run -d android --dart-define-from-file=.env

# Linux Desktop
flutter run -d linux --dart-define-from-file=.env

# Windows Desktop
flutter run -d windows --dart-define-from-file=.env
```

### 4. Build Release Binaries
```bash
# Android APK
flutter build apk --release --dart-define-from-file=.env

# Android App Bundle (Google Play)
flutter build appbundle --release --dart-define-from-file=.env

# Linux Desktop Bundle
flutter build linux --release --dart-define-from-file=.env
./linux/install.sh

# Windows Desktop Executable
flutter build windows --release --dart-define-from-file=.env

# Windows MSIX Package
dart run msix:create
```

---

## Testing & Analysis

AXIS includes **93 test files** covering domain engines, PowerSync schema parity, hardware credential vault, companion sharing, calendar/prayer logic, Arabic RTL widgets, and 1M-record pagination stress tests:

```bash
flutter analyze
flutter test -r compact
```

---

## Module Overview

- **`lib/core/`**: Obsidian Dark & Light themes, offline typography, English/Arabic localization (`l10n`), BLoC/Cubit state, TTL cache, `SecureCredentialVault`, and `go_router` setup.
- **`lib/data/`**: PowerSync SQLite schema & paginated repositories, Supabase connector, companion sharing, mastery badges, Adhan & procedural neural soundscapes, and SHA-256 verified OTA `AppUpdateService`.
- **`lib/domain/`**: Pure Dart engines (`QuickAddParser`, `AutoScheduler`, `CalendarScheduler`, `RecurrenceEngine`, `StreakEngine`, `GamificationEngine`, `FilterEngine`, `HijriDate`, `UpdateChecker`).
- **`lib/ui/shell/`**: Responsive shell switching between compact mobile navigation (`< 900px`) and desktop sidebar (`>= 900px`).
- **`lib/ui/desktop/`**: Desktop Command Center (Command Deck, Projects/Tasks kanban & inspector, 3-pane Journal Vault, Calendar, Focus Timers, Prayer & Habits, Companions, Profile, `Ctrl+K` Omnibar).
- **`lib/ui/`**: Mobile feature screens (Today, Tasks, Calendar, Habits & Prayers, Focus, Notes & Journal, Friends/Companions, Me/Settings, full-screen Adhan alarm).
- **`android/app/src/main/kotlin/com/axis/axis/`**: Native Kotlin bridges for exact Adhan alarms, boot rescheduling, lock-screen wakeup, Android Keystore vault, 3 home screen widgets, and native APK update downloads.

For full architecture diagrams, backend sync rules, and release workflows, see the [root README.md](../README.md).
