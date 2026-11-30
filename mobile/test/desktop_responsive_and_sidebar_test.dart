import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:axis/core/desktop_scroll_behavior.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/locale_service.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/data/focus_session_service.dart';
import 'package:axis/data/habit_repository.dart';
import 'package:axis/data/note_repository.dart';
import 'package:axis/ui/desktop/core/desktop_layout.dart';
import 'package:axis/ui/desktop/desktop_command_center.dart';
import 'package:axis/ui/desktop/screens/command_deck_screen.dart';
import 'package:axis/ui/desktop/screens/journal_vault_screen.dart';
import 'package:axis/ui/desktop/screens/prayer_habits/desktop_habit_row.dart';
import 'package:axis/ui/desktop/screens/prayer_habits_screen.dart';
import 'package:axis/ui/desktop/screens/profile_settings_screen.dart';
import 'package:axis/ui/notes/widgets/daily_journal_card.dart';

Widget _wrapApp(
  Widget child, {
  Locale locale = const Locale('en'),
  TargetPlatform platform = TargetPlatform.linux,
}) {
  return MaterialApp(
    theme: AxisTheme.dark.copyWith(platform: platform),
    scrollBehavior: const DesktopScrollBehavior(),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

void main() {
  setUp(() {
    FocusSessionService().terminateSession();
    LocaleService().setLocale(const Locale('en'));
  });

  tearDown(() {
    FocusSessionService().terminateSession();
    LocaleService().setLocale(const Locale('en'));
  });

  group('Desktop Daily Habits responsiveness', () {
    testWidgets(
      'DesktopHabitRow switches to compact two-line layout on narrow widths so habit name is never cramped',
      (tester) async {
        final habit = Habit(
          id: 'habit_responsive_1',
          name: 'Review weekly engineering architecture & study notes',
          scheduleType: 'Daily',
          category: 'Productivity',
          streakDays: 14,
          remindTime: '08:30',
          isDoneToday: false,
          isEnabled: true,
        );

        await tester.pumpWidget(
          _wrapApp(
            Center(
              child: SizedBox(
                width: 360,
                child: DesktopHabitRow(
                  habit: habit,
                  categories: const [],
                  isEnabled: true,
                  isDone: false,
                  onToggleDone: (_) {},
                  onToggleEnabled: (_) {},
                  onEditHabit: () {},
                  onDeleteHabit: (_) async {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final titleFinder = find.text(habit.name);
        expect(titleFinder, findsOneWidget);
        // Habit title gets generous width (>= 180px) even inside a 360px panel
        expect(tester.getSize(titleFinder).width, greaterThanOrEqualTo(180.0));
        expect(find.text('14d'), findsOneWidget);
      },
    );

    testWidgets(
      'PrayerHabitsScreen stacks cleanly without overflow at narrow desktop width (720x700)',
      (tester) async {
        tester.view.physicalSize = const Size(720, 700);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapApp(const PrayerHabitsScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('DAILY HABITS'), findsOneWidget);
        expect(find.text('DAILY PRAYERS'), findsOneWidget);
      },
    );
  });

  group('Desktop Journal Vault responsiveness', () {
    testWidgets('shows 3 panes on wide desktop (>= 1060px)', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapApp(const JournalVaultScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(JournalVaultNavigatorPane), findsOneWidget);
      expect(find.byType(JournalMarkdownEditorPane), findsOneWidget);
      expect(find.byType(JournalLivePreviewPane), findsOneWidget);
      expect(find.byType(JournalPaneSwitcher), findsNothing);
    });

    testWidgets(
      'adapts to 2-pane Navigator + Editor/Preview switcher on medium width (860px)',
      (tester) async {
        tester.view.physicalSize = const Size(860, 700);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapApp(const JournalVaultScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(JournalVaultNavigatorPane), findsOneWidget);
        expect(find.byType(JournalPaneSwitcher), findsOneWidget);
        expect(find.byKey(const ValueKey('journal_pane_tab_vault')), findsNothing);
        expect(find.byType(JournalMarkdownEditorPane), findsOneWidget);
        expect(find.byType(JournalLivePreviewPane), findsNothing);

        await tester.tap(find.byKey(const ValueKey('journal_pane_tab_preview')));
        await tester.pumpAndSettle();

        expect(find.byType(JournalLivePreviewPane), findsOneWidget);
        expect(find.byType(JournalMarkdownEditorPane), findsNothing);
      },
    );

    testWidgets(
      'adapts to single-pane Vault/Editor/Preview switcher on compact width (620px)',
      (tester) async {
        tester.view.physicalSize = const Size(620, 700);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapApp(const JournalVaultScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(JournalPaneSwitcher), findsOneWidget);
        expect(find.byKey(const ValueKey('journal_pane_tab_vault')), findsOneWidget);
        expect(find.byType(JournalVaultNavigatorPane), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('journal_pane_tab_editor')));
        await tester.pumpAndSettle();
        expect(find.byType(JournalMarkdownEditorPane), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('journal_pane_tab_preview')));
        await tester.pumpAndSettle();
        expect(find.byType(JournalLivePreviewPane), findsOneWidget);
      },
    );
  });

  group('Desktop Profile Achievements scrollbar & responsiveness', () {
    testWidgets(
      'DesktopMasteryBadgesCard renders only a single vertical scrollbar (no double scrollbar) and adapts grid columns',
      (tester) async {
        tester.view.physicalSize = const Size(720, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapApp(const ProfileSettingsScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final badgesCard = find.byType(DesktopMasteryBadgesCard);
        expect(badgesCard, findsOneWidget);

        // Exactly one RawScrollbar inside the achievements card (no duplicate!)
        final rawScrollbars = find.descendant(
          of: badgesCard,
          matching: find.byType(RawScrollbar),
        );
        expect(rawScrollbars, findsOneWidget);

        // Verify responsive narrow width uses 1 column when card width < 430px
        await tester.pumpWidget(
          _wrapApp(
            const Center(
              child: SizedBox(
                width: 380,
                child: DesktopMasteryBadgesCard(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final grid = tester.widget<GridView>(
          find.descendant(
            of: find.byType(DesktopMasteryBadgesCard),
            matching: find.byType(GridView),
          ),
        );
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, 1);
      },
    );
  });

  group('Main Screen Daily Journal & Command Deck responsiveness', () {
    testWidgets(
      'DailyJournalCard renders cleanly at narrow 230px width in both empty and logged states',
      (tester) async {
        await tester.pumpWidget(
          _wrapApp(
            Center(
              child: SizedBox(
                width: 230,
                child: DailyJournalCard(
                  todayJournal: null,
                  streak: 5,
                  onOpenTodayJournal: (_) {},
                  onStartNewJournal: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('High Energy'), findsOneWidget);
        expect(find.text('Reflective'), findsOneWidget);

        final loggedNote = Note(
          id: 'note_daily_resp',
          title: 'Deep Work Milestone Achieved',
          bodyMd: 'Completed the responsive layout architecture for desktop.',
          category: 'journal',
          mood: 'CALM FOCUS',
          createdAt: DateTime.now(),
        );

        await tester.pumpWidget(
          _wrapApp(
            Center(
              child: SizedBox(
                width: 230,
                child: DailyJournalCard(
                  todayJournal: loggedNote,
                  streak: 5,
                  onOpenTodayJournal: (_) {},
                  onStartNewJournal: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Log More Events'), findsOneWidget);
        expect(find.text('View Entry'), findsOneWidget);
      },
    );

    testWidgets(
      'CommandDeckScreen renders cleanly at narrow (700x700) and medium (900x700) widths',
      (tester) async {
        for (final size in [const Size(700, 700), const Size(900, 700)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            _wrapApp(CommandDeckScreen(onNavigateToTab: (_) {})),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byType(DailyJournalCard), findsOneWidget);
        }
        addTearDown(tester.view.resetPhysicalSize);
      },
    );
  });

  group('Desktop animated sidebar hide/show toggle', () {
    testWidgets(
      'toggles sidebar smoothly between 270px and 0px without overflow in LTR and Arabic RTL',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapApp(const DesktopCommandCenter()));
        await tester.pumpAndSettle();

        final sidebarBox =
            find.byKey(const ValueKey('desktop_sidebar_animated_container'));
        final toggleBtn =
            find.byKey(const ValueKey('desktop_sidebar_toggle_button'));

        expect(toggleBtn, findsOneWidget);
        expect(
          tester.getSize(sidebarBox).width,
          closeTo(DesktopLayout.sidebarWidth, 0.5),
        );

        // Hide sidebar and verify mid-animation interpolation & final width == 0
        await tester.tap(toggleBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        final midWidth = tester.getSize(sidebarBox).width;
        expect(midWidth, greaterThan(0.0));
        expect(midWidth, lessThan(DesktopLayout.sidebarWidth));
        expect(tester.takeException(), isNull);

        await tester.pumpAndSettle();
        expect(tester.getSize(sidebarBox).width, closeTo(0.0, 0.5));
        expect(tester.takeException(), isNull);

        // Show sidebar again
        await tester.tap(toggleBtn);
        await tester.pumpAndSettle();
        expect(
          tester.getSize(sidebarBox).width,
          closeTo(DesktopLayout.sidebarWidth, 0.5),
        );
        expect(tester.takeException(), isNull);

        // Arabic RTL verification
        LocaleService().setLocale(const Locale('ar'));
        await tester.pumpWidget(
          _wrapApp(const DesktopCommandCenter(), locale: const Locale('ar')),
        );
        await tester.pumpAndSettle();

        await tester.tap(toggleBtn);
        await tester.pumpAndSettle();
        expect(tester.getSize(sidebarBox).width, closeTo(0.0, 0.5));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
