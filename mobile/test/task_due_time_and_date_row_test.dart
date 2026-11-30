import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/ui/tasks/create_task_sheet.dart';
import 'package:axis/ui/tasks/widgets/task_time_analog_watch.dart';

Widget _buildHost(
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
      data: MediaQueryData(
        size: size,
        padding: const EdgeInsets.only(top: 24),
      ),
      child: appChild!,
    ),
    home: Scaffold(body: child),
  );
}

/// Computes a global tap offset on the circular analog watch dial at [clockIndex]
/// (0 = 12 o'clock, 3 = 3 o'clock / :15, 9 = 9 o'clock / :45, 11 = 11 o'clock).
Offset _watchPointAt(WidgetTester tester, int clockIndex) {
  final rect = tester.getRect(find.byKey(const ValueKey('due_time_analog_watch')));
  final radius = (rect.width / 2) - 26;
  final angle = (clockIndex / 12.0) * 2 * math.pi - (math.pi / 2);
  return Offset(
    rect.center.dx + radius * math.cos(angle),
    rect.center.dy + radius * math.sin(angle),
  );
}

void main() {
  group('CreateTaskSheet Due Time Analog Watch & Picker Tests', () {
    testWidgets(
        'Places Due Time beside Due Date and applies Quick Time Slots + Analog Watch time',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _buildHost(
          CreateTaskSheet(
            isDesktop: false,
            initialDate: DateTime(2026, 12, 5),
            initialTime: '09:00',
            onTaskCreated: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Due Date & Due Time are side-by-side at the same top vertical alignment
      final dateRect =
          tester.getRect(find.byKey(const ValueKey('task_pick_date_button')));
      final timeRect =
          tester.getRect(find.byKey(const ValueKey('task_pick_time_button')));
      expect((dateRect.top - timeRect.top).abs(), lessThan(2.0));

      // Task Duration & Repeat Schedule are side-by-side at the same top vertical alignment
      final durRect =
          tester.getRect(find.byKey(const ValueKey('task_duration_custom_button')));
      final repeatRect =
          tester.getRect(find.byKey(const ValueKey('task_repeat_schedule_button')));
      expect((durRect.top - repeatRect.top).abs(), lessThan(2.0));
      expect(repeatRect.left, greaterThan(durRect.right));

      // Tap Due Time field -> opens TaskTimePickerSheet with analog watch + quick slots
      await tester.tap(find.byKey(const ValueKey('task_pick_time_button')));
      await tester.pumpAndSettle();

      expect(find.byType(TaskTimePickerSheet), findsOneWidget);
      expect(find.byType(TaskTimeAnalogWatch), findsOneWidget);
      expect(find.text('SET DUE TIME'), findsOneWidget);
      expect(find.text('QUICK TIME SLOTS'), findsOneWidget);

      // Tap Afternoon preset (3:00 PM), switch to minute mode, tap 3 o'clock (:15) -> 3:15 PM
      await tester.tap(find.byKey(const ValueKey('due_time_preset_afternoon')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('due_time_minute_mode')));
      await tester.pump();
      await tester.tapAt(_watchPointAt(tester, 3));
      await tester.pump();

      // Apply selected time
      await tester.tap(find.byKey(const ValueKey('due_time_apply_button')));
      await tester.pumpAndSettle();

      expect(find.byType(TaskTimePickerSheet), findsNothing);
      expect(find.text('3:15 PM'), findsOneWidget);

      // Re-open picker and tap Auto -> clears explicit time back to Auto
      await tester.tap(find.byKey(const ValueKey('task_pick_time_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('due_time_auto_button')));
      await tester.pumpAndSettle();

      expect(find.text('Auto'), findsOneWidget);
    });

    testWidgets(
        'Desktop CreateTaskSheet analog watch picks hour, auto-advances to minutes, and toggles PM',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _buildHost(
          CreateTaskSheet(
            isDesktop: true,
            initialDate: DateTime(2026, 12, 5),
            initialTime: '10:00',
            onTaskCreated: () {},
          ),
          size: const Size(1280, 820),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('task_pick_time_button')));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(TaskTimePickerSheet), findsOneWidget);
      expect(find.byType(TaskTimeAnalogWatch), findsOneWidget);

      // Tap 11 o'clock on watch -> sets hour 11 and auto-advances to minute mode
      await tester.tapAt(_watchPointAt(tester, 11));
      await tester.pump();

      // Tap 9 o'clock on watch (now in minute mode) -> sets minute :45
      await tester.tapAt(_watchPointAt(tester, 9));
      await tester.pump();

      // Switch to PM -> 11:45 PM
      await tester.tap(find.byKey(const ValueKey('due_time_pm_button')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('due_time_apply_button')));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      expect(find.text('11:45 PM'), findsOneWidget);

      // On Desktop too: Duration + Repeat and Project + Tags are side-by-side compact buttons
      final durRect =
          tester.getRect(find.byKey(const ValueKey('task_duration_custom_button')));
      final repeatRect =
          tester.getRect(find.byKey(const ValueKey('task_repeat_schedule_button')));
      expect((durRect.top - repeatRect.top).abs(), lessThan(2.0));
      expect(repeatRect.left, greaterThan(durRect.right));

      final projRect =
          tester.getRect(find.byKey(const ValueKey('project_selector_mobile_trigger')));
      final tagRect =
          tester.getRect(find.byKey(const ValueKey('tag_selector_mobile_trigger')));
      expect((projRect.top - tagRect.top).abs(), lessThan(2.0));
      expect(tagRect.left, greaterThan(projRect.right));
    });

    testWidgets(
        'Arabic RTL renders localized Due Time field, analog watch, and quick slots cleanly',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _buildHost(
          CreateTaskSheet(
            isDesktop: false,
            initialDate: DateTime(2026, 12, 5),
            onTaskCreated: () {},
          ),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تاريخ الاستحقاق'), findsOneWidget);
      expect(find.text('وقت الاستحقاق'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('task_pick_time_button')));
      await tester.pumpAndSettle();

      expect(find.byType(TaskTimeAnalogWatch), findsOneWidget);
      expect(find.text('تعيين وقت الاستحقاق'), findsOneWidget);
      expect(find.text('أوقات سريعة'), findsOneWidget);
      expect(find.text('ص'), findsOneWidget);
      expect(find.text('م'), findsOneWidget);
    });
  });
}
