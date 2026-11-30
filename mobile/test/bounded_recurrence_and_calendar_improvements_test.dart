import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/data/task_repository.dart';
import 'package:axis/domain/calendar_lane_layout.dart';
import 'package:axis/domain/calendar_scheduler.dart';
import 'package:axis/domain/recurrence_engine.dart';
import 'package:axis/ui/calendar/mobile_calendar_screen.dart';
import 'package:axis/ui/desktop/screens/command_deck/desktop_task_preview_dialog.dart';
import 'package:axis/ui/tasks/create_task_sheet.dart';
import 'package:axis/ui/tasks/task_detail_sheet.dart';

Widget _wrapApp(
  Widget child, {
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
}) {
  return MaterialApp(
    theme: AxisTheme.dark,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    builder: (context, appChild) => MediaQuery(
      data: MediaQueryData(size: size, padding: const EdgeInsets.only(top: 24)),
      child: appChild!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  group('Bounded Weekly & Daily Recurrence Domain Tests', () {
    test('weekly teaching session with UNTIL occurs every Monday until semester end and stops afterwards', () {
      final rule = RecurrenceEngine.buildWeeklyRule(
        [DateTime.monday],
        untilDate: DateTime(2026, 12, 21),
      );
      expect(rule, 'RRULE:FREQ=WEEKLY;BYDAY=MO;UNTIL=20261221');
      expect(RecurrenceEngine.isWeeklyRule(rule), isTrue);
      expect(RecurrenceEngine.parseUntilDate(rule), DateTime(2026, 12, 21));

      // Before start date (2026-12-07)
      expect(
        RecurrenceEngine.occursOnDate(
          rrule: rule,
          anchorDateStr: '2026-12-07',
          targetDateStr: '2026-11-30',
        ),
        isFalse,
      );
      // Mondays within semester period
      expect(
        RecurrenceEngine.occursOnDate(
          rrule: rule,
          anchorDateStr: '2026-12-07',
          targetDateStr: '2026-12-07',
        ),
        isTrue,
      );
      expect(
        RecurrenceEngine.occursOnDate(
          rrule: rule,
          anchorDateStr: '2026-12-07',
          targetDateStr: '2026-12-14',
        ),
        isTrue,
      );
      expect(
        RecurrenceEngine.occursOnDate(
          rrule: rule,
          anchorDateStr: '2026-12-07',
          targetDateStr: '2026-12-21',
        ),
        isTrue,
      );
      // Monday AFTER semester end (2026-12-28) -> must NOT occur
      expect(
        RecurrenceEngine.occursOnDate(
          rrule: rule,
          anchorDateStr: '2026-12-07',
          targetDateStr: '2026-12-28',
        ),
        isFalse,
      );

      // Next due date stops cleanly (returns empty string) after final Monday
      expect(
        RecurrenceEngine.calculateNextDueDate(
          rule,
          'fixed',
          '2026-12-14',
          '2026-12-14',
        ),
        '2026-12-21',
      );
      expect(
        RecurrenceEngine.calculateNextDueDate(
          rule,
          'fixed',
          '2026-12-21',
          '2026-12-21',
        ),
        '',
      );
      expect(
        RecurrenceEngine.formatHumanReadable(rule, isArabic: false),
        contains('Until 21 Dec 2026'),
      );
    });

    test('daily repeating task for a bounded period expands only within [start..until]', () {
      final rule = RecurrenceEngine.buildDailyRule(
        untilDate: DateTime(2026, 12, 10),
      );
      expect(rule, 'RRULE:FREQ=DAILY;UNTIL=20261210');
      expect(RecurrenceEngine.isDailyRule(rule), isTrue);

      final task = Task(
        id: 't_daily_sprint',
        title: 'Exam Prep Review',
        dueDate: '2026-12-05',
        dueTime: '15:00',
        estimateMin: 45,
        recurrenceRule: rule,
        recurrenceMode: 'fixed',
      );

      expect(CalendarScheduler.expandTasksForDate([task], '2026-12-04'), isEmpty);
      expect(CalendarScheduler.expandTasksForDate([task], '2026-12-05'), hasLength(1));
      expect(CalendarScheduler.expandTasksForDate([task], '2026-12-08'), hasLength(1));
      expect(CalendarScheduler.expandTasksForDate([task], '2026-12-10'), hasLength(1));
      expect(CalendarScheduler.expandTasksForDate([task], '2026-12-11'), isEmpty);

      expect(
        RecurrenceEngine.calculateNextDueDate(rule, 'fixed', '2026-12-09', '2026-12-09'),
        '2026-12-10',
      );
      expect(
        RecurrenceEngine.calculateNextDueDate(rule, 'fixed', '2026-12-10', '2026-12-10'),
        '',
      );
    });
  });

  group('CreateTaskSheet Daily & Bounded Weekly Period UI Tests', () {
    testWidgets('CreateTaskSheet exposes Daily and Weekly modes with Start/End date controls and hydrates UNTIL when editing',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final existingBoundedWeekly = Task(
        id: 't_teach_mon',
        title: 'Physics Teaching',
        dueDate: '2026-12-07',
        dueTime: '15:00',
        estimateMin: 60,
        recurrenceRule: 'RRULE:FREQ=WEEKLY;BYDAY=MO;UNTIL=20261221',
        recurrenceMode: 'fixed',
      );

      await tester.pumpWidget(
        _wrapApp(
          CreateTaskSheet(
            taskToEdit: existingBoundedWeekly,
            onTaskCreated: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Weekly mode is active with Start Date and End Date populated
      expect(find.byKey(const ValueKey('recurrence_mode_daily')), findsOneWidget);
      expect(find.byKey(const ValueKey('recurrence_mode_weekly')), findsOneWidget);
      expect(find.byKey(const ValueKey('recurrence_start_date_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('recurrence_end_date_button')), findsOneWidget);
      expect(find.textContaining('21 Dec 2026'), findsWidgets);

      // Switch to Daily mode -> shows Daily summary & keeps Start/End period controls
      final dailyBtn = find.byKey(const ValueKey('recurrence_mode_daily'));
      await tester.ensureVisible(dailyBtn);
      await tester.tap(dailyBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('Repeats daily'), findsOneWidget);
      expect(find.byKey(const ValueKey('recurrence_end_date_button')), findsOneWidget);
    });
  });

  group('Calendar Task Preview Deduplication Tests', () {
    testWidgets('DesktopTaskPreviewDialog removes redundant top Share & Edit buttons next to Close',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final task = Task(
        id: 't_cal_prev',
        title: 'Monday Lecture',
        dueDate: '2026-12-07',
        dueTime: '15:00',
        estimateMin: 60,
        status: 'todo',
      );

      await tester.pumpWidget(
        _wrapApp(
          DesktopTaskPreviewDialog(initialTask: task),
          size: const Size(900, 800),
        ),
      );
      await tester.pumpAndSettle();

      // Single Edit button and single Share button (in footer, not duplicated at top)
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Share'), findsNothing);
      expect(find.text('Share Task'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('desktop_task_preview_share_button')),
        findsOneWidget,
      );

      // Footer Share & Edit buttons sit well below the top Close button
      final closeTop = tester.getRect(find.byIcon(Icons.close_rounded)).top;
      final editTop = tester.getRect(find.text('Edit')).top;
      final shareTop = tester.getRect(find.text('Share Task')).top;
      expect(editTop, greaterThan(closeTop + 100));
      expect(shareTop, greaterThan(closeTop + 100));
    });

    testWidgets('TaskDetailSheet removes redundant top Share & Edit icons next to Close',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final task = Task(
        id: 't_mob_prev',
        title: 'Mobile Preview Task',
        dueDate: '2026-12-07',
        dueTime: '15:00',
        estimateMin: 45,
        status: 'todo',
      );

      await tester.pumpWidget(_wrapApp(TaskDetailSheet(task: task)));
      await tester.pumpAndSettle();

      // Top header has no edit_outlined icon; bottom bar retains Edit Task & Share with Companion
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.text('Edit Task'), findsOneWidget);
      expect(find.byKey(const ValueKey('task_detail_share_button')), findsOneWidget);
    });
  });

  group('Mobile Calendar Spacing, Time Alignment & Lane Layout Tests', () {
    test('CalendarLaneLayout separates concurrent blocks into side-by-side lanes', () {
      final lanes = CalendarLaneLayout.computeLanes(const [
        CalendarTimeRange(id: 'a', startMinute: 900, endMinute: 960), // 15:00-16:00
        CalendarTimeRange(id: 'b', startMinute: 915, endMinute: 945), // 15:15-15:45
        CalendarTimeRange(id: 'c', startMinute: 1020, endMinute: 1050), // 17:00-17:30
      ]);

      expect(lanes['a']!.laneCount, 2);
      expect(lanes['b']!.laneCount, 2);
      expect(lanes['a']!.laneIndex, isNot(lanes['b']!.laneIndex));
      expect(lanes['c']!.laneCount, 1);
      expect(lanes['c']!.laneIndex, 0);
    });

    testWidgets('MobileCalendarScreen gives spacious 120px/hr slots so consecutive 15m tasks never overlap and supports zoom',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final date = DateTime(2026, 12, 7);
      final tasks = [
        Task(
          id: 't_1500',
          title: 'First 15m Slot',
          dueDate: '2026-12-07',
          dueTime: '15:00',
          estimateMin: 15,
          priority: 1,
        ),
        Task(
          id: 't_1515',
          title: 'Second 15m Slot',
          dueDate: '2026-12-07',
          dueTime: '15:15',
          estimateMin: 15,
          priority: 2,
        ),
      ];

      await tester.pumpWidget(
        _wrapApp(
          MobileCalendarScreen(
            initialSelectedDate: date,
            initialTasks: tasks,
            initialHabits: const [],
            initialPrayers: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to 15:00 slot
      final firstFinder = find.byKey(const ValueKey('mobile_task_t_1500'));
      final secondFinder = find.byKey(const ValueKey('mobile_task_t_1515'));
      await tester.ensureVisible(firstFinder);
      await tester.pumpAndSettle();

      final rect1 = tester.getRect(firstFinder);
      final rect2 = tester.getRect(secondFinder);

      // At 120px/hr: 15m = 30px -> second task starts cleanly at or below first task bottom (zero overlap!)
      expect(rect2.top, greaterThanOrEqualTo(rect1.bottom));
      expect(rect2.top - rect1.top, closeTo(30.0, 1.0));

      // Sub-hour :30 label is displayed in the gutter
      expect(find.text('15:30'), findsOneWidget);

      // Zoom button expands spacing from 1x (120px/hr) to 1.5x (180px/hr -> 45px per 15m)
      await tester.tap(find.byKey(const ValueKey('mobile_calendar_zoom_button')));
      await tester.pumpAndSettle();

      expect(find.text('1.5x'), findsOneWidget);
      final zoomedRect1 = tester.getRect(firstFinder);
      final zoomedRect2 = tester.getRect(secondFinder);
      expect(zoomedRect2.top - zoomedRect1.top, closeTo(45.0, 1.0));
    });
  });
}
