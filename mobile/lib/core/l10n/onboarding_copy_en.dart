import 'package:axis/core/l10n/onboarding_copy.dart';

/// English tour copy (concise essentials only). Order matches `OnboardingStep.values`.
const List<OnboardingCopy> onboardingCopyEn = [
  // welcome
  OnboardingCopy(
    eyebrow: 'WELCOME TO AXIS',
    title: 'One calm workspace for your day',
    summary:
        'Tasks, prayers, habits, focus and notes — saved locally and ready offline.',
    points: [
      OnboardingPoint(
        'Offline first, synced everywhere',
        'Changes save instantly on this device and sync across Android, Linux and Windows.',
      ),
      OnboardingPoint(
        'Built around your rhythm',
        'Switch anytime between English and Arabic (RTL) with Gregorian and Hijri dates.',
      ),
    ],
  ),
  // plan
  OnboardingCopy(
    eyebrow: 'PLAN & FOCUS',
    title: 'Capture, schedule, lock in',
    summary: 'Everything you need to plan and finish deep work sits on one timeline.',
    points: [
      OnboardingPoint(
        'Smart tasks & auto-schedule',
        'Type natural quick-add sentences, track priorities and checklists, or fill open slots automatically.',
      ),
      OnboardingPoint(
        'Unified calendar',
        'See tasks, habit blocks and prayer windows together on one zoomable timeline.',
      ),
      OnboardingPoint(
        'Focus timer & soundscapes',
        'Run Pomodoro sessions linked to any task with Zen mode and offline ambient audio.',
      ),
    ],
  ),
  // deen
  OnboardingCopy(
    eyebrow: 'PRAYER, HABITS & NOTES',
    title: 'Faith, continuity and reflection',
    summary: 'Daily anchors built to stay dependable without internet.',
    points: [
      OnboardingPoint(
        'Offline Adhan alarms & Qibla',
        'Exact lock-screen Adhan alerts with custom audio, one-tap checkoffs and a live Qibla compass.',
      ),
      OnboardingPoint(
        'Streak-safe habits',
        'Pause habits without losing history, use streak freezes and get pre-slot reminders.',
      ),
      OnboardingPoint(
        'Notes & trusted companions',
        'Keep a Markdown daily journal and share tasks or prayer accountability with friends.',
      ),
    ],
  ),
  // widgets
  OnboardingCopy(
    eyebrow: 'HOME SCREEN WIDGETS',
    title: 'Your day at a glance',
    summary: 'Three Android widgets keep essentials visible without opening the app.',
    points: [
      OnboardingPoint(
        'Today Tasks',
        'Pending and overdue tasks, a progress bar and the next due time.',
      ),
      OnboardingPoint(
        'Prayer Times',
        'All five prayers, sunrise and the Hijri date in one card.',
      ),
      OnboardingPoint(
        'Habit Streaks',
        'Today\'s habits and your current daily streak.',
      ),
    ],
  ),
  // ready
  OnboardingCopy(
    eyebrow: 'READY',
    title: 'You are set to start',
    summary: 'One optional Android alarm check, plus where to find everything.',
    points: [
      OnboardingPoint(
        'Quick navigation',
        'Use the centre Today tab as home, the top bar for Calendar and Me, or Ctrl+K on desktop.',
      ),
      OnboardingPoint(
        'Replay anytime',
        'Reopen this guide from Me (or Profile & Settings on desktop) under App Tour.',
      ),
    ],
  ),
];
