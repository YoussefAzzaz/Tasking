import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/ui/tasks/create_task_sheet.dart';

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

void main() {
  group('CreateTaskSheet Due Time & Redesigned Picker Tests', () {
    testWidgets('Places Due Time beside Due Date, removes quick date chips, and applies time via TaskTimePickerSheet',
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

      // Quick date chips (Today / Tomorrow / In 3 Days) are removed
      expect(find.text('Today'), findsNothing);
      expect(find.text('Tomorrow'), findsNothing);
      expect(find.text('In 3 Days'), findsNothing);

      // Tap Due Time field -> opens TaskTimePickerSheet
      await tester.tap(find.byKey(const ValueKey('task_pick_time_button')));
      await tester.pumpAndSettle();

      expect(find.byType(TaskTimePickerSheet), findsOneWidget);
      expect(find.text('SET DUE TIME'), findsOneWidget);
      expect(find.text('QUICK TIME SLOTS'), findsOneWidget);

      // Tap Afternoon preset (3:00 PM), then nudge +15m -> 3:15 PM
      await tester.tap(find.byKey(const ValueKey('due_time_preset_afternoon')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('due_time_nudge_15')));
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

    testWidgets('Desktop CreateTaskSheet opens TaskTimePickerSheet in Dialog with steppers and quarter-hour snap',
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

      // Increment hour (10 -> 11), snap minute to :45, switch to PM -> 11:45 PM
      await tester.tap(find.byKey(const ValueKey('due_time_hour_up')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('due_time_quarter_45')));
      await tester.pump();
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

    testWidgets('Arabic RTL renders localized Due Time field and TaskTimePickerSheet cleanly',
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
      expect(find.text('اليوم'), findsNothing);
      expect(find.text('غداً'), findsNothing);
      expect(find.text('خلال 3 أيام'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('task_pick_time_button')));
      await tester.pumpAndSettle();

      expect(find.text('تعيين وقت الاستحقاق'), findsOneWidget);
      expect(find.text('أوقات سريعة'), findsOneWidget);
    });
  });
}
