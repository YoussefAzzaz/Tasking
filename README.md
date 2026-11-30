# AXIS — Offline-First Productivity, Discipline & Prayer Cockpit

<p align="center">
  <img src="Logo.png" alt="AXIS Logo" width="140" />
</p>

<p align="center">
  <strong>Local-First Cross-Platform Productivity Suite, Islamic Prayer & Habit Telemetry, Focus Cockpit, and Mutual Accountability for Android, Linux & Windows</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Version-1.3.4-6366F1?style=for-the-badge" alt="Version 1.3.4">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.13+-0175C2?style=for-the-badge&logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/PowerSync-Offline--First-059669?style=for-the-badge" alt="PowerSync">
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=for-the-badge&logo=supabase" alt="Supabase">
  <img src="https://img.shields.io/badge/Targets-Android%20%7C%20Linux%20%7C%20Windows-0EA5E9?style=for-the-badge" alt="Targets">
  <img src="https://img.shields.io/badge/Test%20Suites-93%20Files-10B981?style=for-the-badge" alt="93 Test Files">
</p>

---

## Table of Contents

1. [Overview & Philosophy](#overview--philosophy)
2. [How AXIS Works](#how-axis-works)
3. [Architecture](#architecture)
4. [Feature Spectrum](#feature-spectrum)
5. [Security, Privacy & Release Integrity](#security-privacy--release-integrity)
6. [Installation & Setup](#installation--setup)
   - [Prerequisites](#prerequisites)
   - [Environment Configuration](#environment-configuration)
   - [Running in Development](#running-in-development)
   - [Building Release Packages](#building-release-packages)
   - [Automated CI & GitHub Releases](#automated-ci--github-releases)
7. [Testing & Quality Assurance](#testing--quality-assurance)
8. [Directory Structure](#directory-structure)

---

## Overview & Philosophy

**AXIS** is a local-first personal productivity cockpit and Islamic prayer, habit, note, and focus accountability application. Built with a single adaptive Flutter codebase plus native Android Kotlin bridges, AXIS bridges high-speed mobile capture and full-screen prayer alarms with a high-density desktop command center.

### The Core Daily Cadence

AXIS structures each day around five disciplined phases:

```text
[ CAPTURE ] ──> [ PLAN ] ──> [ FOCUS ] ──> [ REVIEW ] ──> [ REFLECT ]
 Quick-Add       Priority     Pomodoro &    Streaks,       Markdown
 & Omnibar       Calendar     Soundscapes   Prayers & XP   Journaling
```

- **Capture:** Zero-friction task entry via natural language quick-add or the desktop Omnibar (`Ctrl + K`).
- **Plan:** 3-tier priority matrix (`P1` High, `P2` Medium, `P3` Normal), projects, tags, time-blocking calendar, and auto-scheduling around prayer and busy blocks.
- **Focus:** Configurable Pomodoro timer with task attachment, procedural offline ambient soundscapes, and distraction-free Zen mode.
- **Review:** Daily prayer obligations, habit continuity streaks, companion accountability check-ins, and deterministic XP / mastery badge progression.
- **Reflect:** Obsidian-style markdown notes and daily journal debriefs with mood and energy telemetry.

---

## How AXIS Works

### 1. Local-First SQLite Replication (PowerSync + Supabase)
- **Zero-Latency Local Writes:** Every mutation (tasks, habits, prayers, notes, focus sessions, shares) writes immediately to local SQLite via [PowerSync](https://www.powersync.com/) for instant optimistic UI updates.
- **Bi-Directional Cloud Sync:** Changes stream asynchronously to [Supabase PostgreSQL](https://supabase.com/) over a persistent sync connection, reconciling cleanly after offline periods.
- **Local vs. UTC Date Separation:** User-facing calendar days, habit streaks, and daily prayer resets use explicit local `YYYY-MM-DD` keys, while replication and audit timestamps (`created_at`, `updated_at`, `deleted_at`, `completed_at`) use ISO-8601 UTC.

### 2. High-Performance Pagination
Repositories (`TaskRepository`, `NoteRepository`, and related stores) use indexed SQLite tables with `LIMIT` & `OFFSET` pagination, validated by stress benchmarks up to **1,000,000 tasks and notes** to prevent mobile memory exhaustion.

### 3. Adaptive Mobile & Desktop UX
A single responsive Flutter shell adapts across viewports:
- **Compact (< 900px):** One-thumb bottom navigation bar, modal bottom sheets, swipe interactions, Qibla compass, full-screen Adhan alarm, and Android home screen widgets.
- **Expanded (>= 900px):** Desktop Command Center with collapsible sidebar rail, `Ctrl + K` Omnibar, multi-pane Projects/Tasks kanban & inspector, 3-pane Markdown Journal Vault, zoomable Day/Week Calendar, and keyboard shortcuts.

### 4. Dual Theme & Offline Typography
- **Obsidian Dark** (`#051424` canvas, `#122131` surface, `#6366F1` indigo, `#0EA5E9` cyan, `#4EDEA3` emerald) and **Light** (`#F1F5F9` canvas, `#FFFFFF` surface) themes.
- Bundled offline `.ttf` fonts (`SpaceGrotesk`, `Geist`, `JetBrainsMono`, `SpaceMono`, `FiraCode`) — zero runtime font network fetching.

---

## Architecture

```text
┌────────────────────────────────────────────────────────────────────────────┐
│                         PRESENTATION LAYER (UI)                            │
│  ┌────────────────────────────────┐    ┌────────────────────────────────┐  │
│  │     Mobile Layout (<900px)     │    │   Desktop Command Center       │  │
│  │ Bottom Bar, Sheets, Widgets,   │    │ Sidebar Rail, Omnibar (Ctrl+K) │  │
│  │ Full-Screen Adhan, Qibla Dial  │    │ Kanban, 3-Pane Vault, Calendar │  │
│  └───────────────┬────────────────┘    └───────────────┬────────────────┘  │
│                  └──────────────────┬──────────────────┘                   │
│                                     ▼                                      │
│                     State Management (BLoC / Cubits)                       │
│            AuthBloc  •  TasksBloc  •  FocusCubit  •  LocaleCubit           │
└─────────────────────────────────────┬──────────────────────────────────────┘
                                      │
┌─────────────────────────────────────▼──────────────────────────────────────┐
│                         DOMAIN LAYER (PURE DART)                           │
│  QuickAddParser • AutoScheduler • CalendarScheduler • RecurrenceEngine     │
│  StreakEngine • GamificationEngine • FilterEngine • HijriDate              │
│  IdGenerator • UpdateChecker (verified against /contract/*.json vectors)   │
└─────────────────────────────────────┬──────────────────────────────────────┘
                                      │
┌─────────────────────────────────────▼──────────────────────────────────────┐
│                      DATA & NATIVE PLATFORM LAYER                          │
│  Repositories (Tasks, Projects, Tags, Habits, Prayers, Notes, Focus,       │
│  Friends, CompanionShares, Badges, Profile) • SecureCredentialVault        │
│  AppUpdateService • NeuralSoundService • AdhanSoundService                 │
│  Native Android Kotlin: Adhan Alarm/Boot/Wakeup/KeepAlive, Keystore,       │
│  3 Home Screen Widgets, NativeUpdateDownloader                             │
│                                     │                                      │
│                    Local SQLite Database (PowerSync)                       │
└─────────────────────────────────────┼──────────────────────────────────────┘
                                      │ Streaming Sync & Realtime
┌─────────────────────────────────────▼──────────────────────────────────────┐
│                           BACKEND CLOUD LAYER                              │
│  Supabase (PostgreSQL 15+): Versioned Migrations • Row-Level Security      │
│  Auth • SECURITY DEFINER RPCs • Realtime • Storage • PowerSync Sync Rules  │
└────────────────────────────────────────────────────────────────────────────┘
```

---

## Feature Spectrum

### 1. Task Matrix & Project Workspace
- **3-Tier Priority System:** Distinct visual hierarchy for `P1` High (Crimson), `P2` Medium (Amber), and `P3` Normal (Indigo).
- **Natural Language Quick-Add:** Parses phrases such as `"Review specs tmr at 3pm p1 #dev 45m every weekday"` into due date, time, priority, project, estimate, and recurrence.
- **Auto-Scheduler Engine:** Packs pending tasks into open work windows around busy blocks with configurable buffers.
- **Recurrence Engine:** Daily, weekly, and monthly `RRULE` schedules supporting fixed due-date or completion-date rollover.
- **Inline Checklists & Filtering:** Markdown checkboxes (`- [ ]`) rendered as live progress meters; views for Inbox, Today, Upcoming, Outdated, and Projects, plus custom tags and filter studio.

### 2. Unified Time-Blocking Calendar (Mobile & Desktop)
- **All-in-One Timeline:** Displays scheduled Tasks, Habit slots, and Islamic Prayer windows together on one timeline.
- **Zoom & Collision Awareness:** Configurable grid resolutions (`1h`, `30m`, `15m`) with overlap detection.
- **Gregorian & Hijri Dates:** Built-in offline Kuwaiti tabular astronomical Hijri calendar conversion (`HijriDate`).

### 3. Islamic Prayer Telemetry, Native Adhan Alarms & Qibla
- **Offline Astronomical Calculation:** Computes Fajr, Dhuhr, Asr, Maghrib, and Isha locally from GPS coordinates via `adhan_dart`.
- **Native Android Exact Adhan Alarms:** Lock-screen full-screen Adhan alarm activity, exact alarm permission checks (Android 12+), foreground keep-alive service (Android 14/15 compliant), and automatic boot rescheduling (`AdhanBootReceiver` + `AdhanAlarmStore`).
- **Adhan Audio Library:** Bundled Muadhin recordings (Makkah, Madinah, Mishary Alafasy), preview playback, and custom device audio import.
- **Qibla Compass:** Real-time magnetometer heading dial with smoothing and azimuth telemetry.
- **Daily Obligations Card:** One-tap prayer completion capsules synced across devices and companions.

### 4. Habits & Continuity Engine
- **Flexible Schedules:** Daily, specific-day weekly, or interval routines with pause/enable toggles that preserve streak history.
- **Continuity & Streak Telemetry:** Multi-cadence streak calculations, freeze allowances, and weekly consistency grids.
- **Habit Categories & Smart Reminders:** Custom categories (icons, colors, ordering) and pre-target notification reminders.

### 5. Focus Cockpit, Pomodoro & Procedural Soundscapes
- **Customizable Protocols:** Configurable work sessions, short breaks, and long breaks with floating persistent focus bar across screens.
- **Task Attachment:** Link any pending task to track actual vs. estimated focus minutes.
- **Offline Procedural Neural Soundscapes:** Synthesizes seamless looping ambient WAV tracks locally in a background isolate (`Alpha Wave 10Hz`, `Gentle Rain`, `Deep Space`, `Campfire Glow`) with zero internet usage.
- **Zen Fullscreen Mode:** Distraction-free dark timer interface.

### 6. Markdown Notes Vault & Daily Journal
- **Obsidian-Style Markdown:** Live preview, formatting toolbar, auto-continuing markdown lists, headers, quotes, and code blocks.
- **Daily Journal Debriefs:** Morning and evening reflection cards with mood and energy telemetry plus journal streak calendar.
- **Organization & Reading Controls:** Custom note categories, pinning, date filters, and persistent reading font-size controls (`Aa`).

### 7. Companions, Accountability & Collaborative Sharing
- **Companion Circle:** Connect with peers via unique alphanumeric friend codes (`AXIS-XXXX`).
- **Mutual Prayer & Activity Visibility:** Live companion prayer checklists, activity stream, and XP standings leaderboard.
- **Item Sharing & Two-Way Collaboration:** Share Tasks, Habits, Notes, or Projects as either a **Copy** or a **Collaborative** live-synced task with accept/decline workflows and deletion notices.

### 8. Gamification & Mastery Badges
- **Deterministic XP Engine:** Awards XP for on-time task completions (weighted by priority), completed focus sessions, habits, and prayers.
- **Level Progression & Mastery Registry:** Quadratic level curve with operator ranks and unlockable mastery badges across Execution, Focus, Consistency, and Knowledge.

### 9. Native Android Home Screen Widgets
- **Today Tasks Widget** (`TodayTasksWidgetProvider`)
- **Prayer Times Widget** (`PrayerTimesWidgetProvider`)
- **Habit Streak Widget** (`HabitStreakWidgetProvider`)

### 10. Full Bilingual & RTL Parity (English & Arabic)
- Complete English (`en`, LTR) and Arabic (`ar`, RTL) UI localization via `AppLocalizations` and persisted `LocaleService`.
- Automatic bidirectional text direction detection for mixed Arabic/English titles and markdown notes.

---

## Security, Privacy & Release Integrity

- **Hardware-Backed Credential Vault (`SecureCredentialVault`):** Per-installation CSPRNG 256-bit keys stored via Android Keystore (`AxisVaultKeystore.kt`, AES/GCM) on Android and owner-only (`0600`) local key files on desktop. No static compile-time encryption secrets.
- **Row-Level Security & Multi-Tenant Isolation:** Every Supabase table enforces RLS with explicit ownership or verified companion-relationship checks, `SET search_path = public, pg_temp` on `SECURITY DEFINER` RPCs, and user-scoped PowerSync sync rules.
- **Verified Over-the-Air (OTA) Updates:** `AppUpdateService` checks GitHub Releases over HTTPS on trusted domains (`github.com`, `*.githubusercontent.com`, `*.supabase.co`), verifies `SHA256SUMS.txt` SHA-256 digests before launching native installers, and never falls back across OS architectures.

---

## Installation & Setup

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel bundling Dart `^3.13.4`)
- [Git](https://git-scm.com/)
- **Android:** Android Studio, Android SDK (API 34+), and Java 17+.
- **Linux:** `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, `liblzma-dev`, `libgstreamer1.0-dev`, `libgstreamer-plugins-base1.0-dev`.
- **Windows:** Windows 10/11 with Visual Studio 2022 ("Desktop development with C++" workload).
- *(Optional)* **iOS / macOS:** macOS with Xcode 15+ and CocoaPods (scaffolded in Flutter; primary CI/release builds target Android, Linux, and Windows).

### Environment Configuration

1. Clone the repository:
   ```bash
   git clone https://github.com/YoussefAzzaz/Tasking.git
   cd Tasking
   ```

2. Create your local environment file from the template (never commit `.env` or keystores):
   ```bash
   cp mobile/.env.example mobile/.env
   ```

3. Populate `mobile/.env`:
   ```env
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your-anon-key
   POWERSYNC_URL=https://your-instance.powersync.journeyapps.com
   ```

4. Install Flutter dependencies:
   ```bash
   cd mobile
   flutter pub get
   ```

### Running in Development

```bash
cd mobile

# Android
flutter run -d android --dart-define-from-file=.env

# Linux Desktop
flutter run -d linux --dart-define-from-file=.env

# Windows Desktop
flutter run -d windows --dart-define-from-file=.env
```

### Building Release Packages

```bash
cd mobile

# Android APK
flutter build apk --release --dart-define-from-file=.env

# Android App Bundle (Play Store)
flutter build appbundle --release --dart-define-from-file=.env

# Linux Desktop Release
flutter build linux --release --dart-define-from-file=.env
# Optional: register desktop launcher & icon on Linux
./linux/install.sh

# Windows Desktop Release
flutter build windows --release --dart-define-from-file=.env

# Windows MSIX Package
dart run msix:create
```

### Automated CI & GitHub Releases
- **CI (`.github/workflows/ci.yml`):** Runs `flutter analyze`, `flutter test -r compact`, and modified-file 400-line checks on pushes and pull requests to `main`.
- **Releases (`.github/workflows/release.yml`):** Pushing a `v*` tag automatically builds and publishes the signed Android APK, Linux x64 tarball, Windows x64 ZIP, and `SHA256SUMS.txt` checksums to GitHub Releases.

---

## Testing & Quality Assurance

AXIS includes **93 test files** under `mobile/test/` spanning pure domain unit tests, contract vector verification (`/contract/*.json`), repository/sync/vault service tests, widget & Arabic RTL localization tests, regression suites, and 1M-record pagination stress benchmarks:

```bash
cd mobile

# Static analysis
flutter analyze

# Full test suite
flutter test -r compact

# Full suite including stress benchmarks with expanded timeout
flutter test --timeout=5m
```

Key test categories:
- **Domain & Contract Engines:** [recurrence_and_scheduler_unit_test.dart](mobile/test/recurrence_and_scheduler_unit_test.dart), [domain_engines_unit_test.dart](mobile/test/domain_engines_unit_test.dart), [quick_add_parser_test.dart](mobile/test/quick_add_parser_test.dart), [id_generator_test.dart](mobile/test/id_generator_test.dart), [update_checker_test.dart](mobile/test/update_checker_test.dart).
- **Security, Sync & Data:** [secure_credential_vault_test.dart](mobile/test/secure_credential_vault_test.dart), [powersync_schema_test.dart](mobile/test/powersync_schema_test.dart), [pagination_limit_offset_unit_test.dart](mobile/test/pagination_limit_offset_unit_test.dart), [supabase_connector_test.dart](mobile/test/supabase_connector_test.dart).
- **Prayers, Habits & Sharing:** [prayer_calculator_test.dart](mobile/test/prayer_calculator_test.dart), [qibla_service_test.dart](mobile/test/qibla_service_test.dart), [companion_task_sharing_e2e_test.dart](mobile/test/companion_task_sharing_e2e_test.dart), [home_widgets_test.dart](mobile/test/home_widgets_test.dart).
- **UI, Desktop & RTL Localization:** [desktop_command_center_test.dart](mobile/test/desktop_command_center_test.dart), [desktop_calendar_screen_test.dart](mobile/test/desktop_calendar_screen_test.dart), [mobile_calendar_screen_test.dart](mobile/test/mobile_calendar_screen_test.dart), [localization_test.dart](mobile/test/localization_test.dart).
- **Scale Benchmarks:** [stress_benchmark_test.dart](mobile/test/stress_benchmark_test.dart).

---

## Directory Structure

```text
.
├── .github/workflows/           # CI checks and multi-platform release automation
├── backend/
│   ├── powersync/               # PowerSync sync-rules.yaml and Docker configuration
│   └── supabase/migrations/     # Versioned PostgreSQL migrations, RLS policies, RPCs
├── branding/                    # Vector & raster brand logos, adaptive icons
├── contract/                    # Frozen JSON contract test vectors for domain engines
├── Design/                      # Design tokens and UI specifications
├── docs/                        # Architecture documentation and changelogs
├── mobile/                      # Unified Flutter application (Android, Linux, Windows)
│   ├── android/                 # Native Kotlin Adhan alarms, Keystore vault, 3 home widgets
│   ├── assets/                  # Offline fonts, logos, bundled Adhan audio files
│   ├── linux/                   # Linux runner & FreeDesktop installer script
│   ├── windows/                 # Windows runner & MSIX packaging config
│   ├── lib/
│   │   ├── core/                # Theme, typography, l10n (en/ar), BLoCs, vault, router
│   │   ├── data/                # Repositories, PowerSync schema, sharing, OTA updates, audio
│   │   ├── domain/              # Pure Dart engines (Scheduler, Calendar, RRULE, Hijri, XP)
│   │   └── ui/                  # Adaptive Mobile & Desktop Command Center screens
│   └── test/                    # 93 unit, integration, widget, RTL, and benchmark test files
├── scripts/                     # Release helper scripts
├── AGENTS.md                    # Engineering standards and agent guidelines
├── SPEC.md                      # Detailed technical specification
└── README.md                    # Project documentation
```
