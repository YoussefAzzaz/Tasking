import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/data/habit_repository.dart';
import 'package:axis/data/project_repository.dart';
import 'package:axis/data/task_repository.dart';
import 'package:axis/ui/habits/widgets/habit_category_card.dart';
import 'package:axis/ui/habits/create_habit_sheet.dart';
import 'package:axis/ui/tasks/project_big_task_card.dart';
import 'package:axis/ui/tasks/inbox_tab.dart';
import 'package:axis/ui/tasks/task_filter_sheet.dart';
import 'package:axis/ui/tasks/create_task_sheet.dart';

class _FakeTaskRepo extends TaskRepository {
  final _controller = StreamController<List<Task>>.broadcast();

  @override
  Stream<List<Task>> watchTasks({int? limit, int? offset}) => _controller.stream;

  void emit(List<Task> tasks) => _controller.add(tasks);
  void dispose() => _controller.close();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Expand/Shrink Animation Tests', () {
    testWidgets('HabitCategoryCard includes AnimatedRotation and AnimatedSize for smooth toggle', (tester) async {
      final habits = [
        Habit(id: 'h1', name: 'Read Quran', scheduleType: 'daily', isDoneToday: false),
        Habit(id: 'h2', name: 'Gym Workout', scheduleType: 'daily', isDoneToday: true),
      ];
      const category = HabitCategory(id: 'cat_health', name: 'Health & Deen', icon: 'health');

      await tester.pumpWidget(
        MaterialApp(
          theme: AxisTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: HabitCategoryCard(
                category: category,
                color: Colors.green,
                habits: habits,
                onToggleHabit: (id, done) {},
                onEditHabit: (_) {},
                onDeleteHabit: (_) {},
                onAddHabit: () {},
              ),
            ),
          ),
        ),
      );

      // Verify AnimatedRotation and AnimatedSize exist in the widget hierarchy
      expect(find.byType(AnimatedRotation), findsOneWidget);
      expect(find.byType(AnimatedSize), findsOneWidget);
      expect(find.text('Read Quran'), findsOneWidget);

      // Tap header to collapse
      await tester.tap(find.text('Health & Deen'));
      await tester.pump(); // start animation
      await tester.pump(const Duration(milliseconds: 150)); // mid-animation
      await tester.pumpAndSettle(); // finish animation

      // When collapsed, AnimatedRotation turns to 0.0 and habits list shrinks
      final rotation = tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
      expect(rotation.turns, equals(0.0));
      expect(find.text('Read Quran'), findsNothing);

      // Tap again to expand
      await tester.tap(find.text('Health & Deen'));
      await tester.pump();
      await tester.pumpAndSettle();

      final expandedRotation = tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
      expect(expandedRotation.turns, equals(0.5));
      expect(find.text('Read Quran'), findsOneWidget);
    });

    testWidgets('ProjectBigTaskCard includes AnimatedRotation and AnimatedSize for smooth toggle', (tester) async {
      final project = Project(id: 'proj_1', name: 'Alpha Release', color: '#6366F1');
      final subtasks = [
        Task(id: 't1', title: 'Setup CI/CD Pipeline', status: 'todo'),
        Task(id: 't2', title: 'Deploy Staging', status: 'done'),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AxisTheme.dark,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProjectBigTaskCard(
                project: project,
                color: Colors.indigo,
                subtasks: subtasks,
                taskRepo: TaskRepository(),
                projectRepo: ProjectRepository(),
                onAddSubtask: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AnimatedRotation), findsOneWidget);
      expect(find.byType(AnimatedSize), findsOneWidget);
      expect(find.text('Setup CI/CD Pipeline'), findsOneWidget);

      // Tap header to collapse
      await tester.tap(find.text('Alpha Release'));
      await tester.pump();
      await tester.pumpAndSettle();

      final rotation = tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
      expect(rotation.turns, equals(0.0));
      expect(find.text('Setup CI/CD Pipeline'), findsNothing);

      // Tap again to expand
      await tester.tap(find.text('Alpha Release'));
      await tester.pump();
      await tester.pumpAndSettle();

      final expandedRotation = tester.widget<AnimatedRotation>(find.byType(AnimatedRotation));
      expect(expandedRotation.turns, equals(0.5));
      expect(find.text('Setup CI/CD Pipeline'), findsOneWidget);
    });
  });

  group('InboxTab Today Filtering Tests', () {
    testWidgets('InboxTab displays only today tasks (both done and todo), excluding other dates', (tester) async {
      final repo = _FakeTaskRepo();
      final filterNotifier = ValueNotifier<TaskFilterCriteria>(const TaskFilterCriteria());
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final yesterdayStr = DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 1)));
      final tomorrowStr = DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 1)));

      final allTasks = [
        Task(id: 't_today_todo', title: 'Today Pending Task', dueDate: todayStr, status: 'todo'),
        Task(id: 't_today_done', title: 'Today Finished Task', dueDate: todayStr, status: 'done'),
        Task(id: 't_yesterday', title: 'Yesterday Task', dueDate: yesterdayStr, status: 'todo'),
        Task(id: 't_tomorrow', title: 'Tomorrow Task', dueDate: tomorrowStr, status: 'todo'),
        Task(id: 't_no_date', title: 'No Date Task', dueDate: null, status: 'todo'),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AxisTheme.dark,
          home: Scaffold(
            body: InboxTab(
              repo: repo,
              filterCriteria: filterNotifier,
            ),
          ),
        ),
      );

      repo.emit(allTasks);
      await tester.pump();

      // Only today's tasks should be rendered (both todo and done)
      expect(find.text('Today Pending Task'), findsOneWidget);
      expect(find.text('Today Finished Task'), findsOneWidget);

      // Tasks from other dates or no date must not appear in Inbox
      expect(find.text('Yesterday Task'), findsNothing);
      expect(find.text('Tomorrow Task'), findsNothing);
      expect(find.text('No Date Task'), findsNothing);

      repo.dispose();
    });
  });

  group('CreateHabitSheet Non-Daily Frequency Tests', () {
    testWidgets('Switching frequency to weekly shows optional time without forcing time input', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AxisTheme.dark,
          home: Scaffold(
            body: CreateHabitSheet(
              onHabitCreated: () {},
            ),
          ),
        ),
      );

      // Initially Daily with required time
      expect(find.text('TIME *'), findsOneWidget);

      // Tap Frequency dropdown and select Weekly
      await tester.tap(find.text('Daily (00:00)'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Weekly (Fri)').last);
      await tester.pumpAndSettle();

      // Time should now be optional and set to Anytime (not requiring exact time)
      expect(find.text('TIME (OPTIONAL)'), findsOneWidget);
      expect(find.text('Anytime'), findsOneWidget);
      expect(find.text('Non-daily habits do not require an exact time of day.'), findsOneWidget);
    });
  });

  group('CreateTaskSheet Due Time & Duration Picker Tests', () {
    testWidgets('CreateTaskSheet shows Due Date + Due Time top row, hides quick date chips, and updates duration presets', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AxisTheme.dark,
          home: Scaffold(
            body: CreateTaskSheet(
              onTaskCreated: () {},
            ),
          ),
        ),
      );

      // Top row displays DUE DATE and DUE TIME (no Today / Tomorrow / In 3 Days chips)
      expect(find.text('DUE DATE'), findsOneWidget);
      expect(find.text('DUE TIME'), findsOneWidget);
      expect(find.byKey(const ValueKey('task_pick_time_button')), findsOneWidget);
      expect(find.text('Today'), findsNothing);
      expect(find.text('Tomorrow'), findsNothing);
      expect(find.text('In 3 Days'), findsNothing);

      // Duration section displays Micro badge and default 15 min without inline 5m/10m/15m/25m preset chips
      expect(find.text('TASK DURATION'), findsOneWidget);
      expect(find.text('Micro'), findsOneWidget);
      expect(find.text('15 min'), findsOneWidget);
      expect(find.text('5m'), findsNothing);
      expect(find.text('10m'), findsNothing);
      expect(find.text('15m'), findsNothing);
      expect(find.text('25m'), findsNothing);
      expect(find.text('30m'), findsNothing);
      expect(find.byIcon(Icons.bolt_rounded), findsWidgets);

      // Opening TaskDurationPickerSheet and selecting 30m switches badge to Focus
      final durationBtn = find.byKey(const ValueKey('task_duration_custom_button'));
      await tester.ensureVisible(durationBtn);
      await tester.tap(durationBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('30m'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply 30m Timer'));
      await tester.pumpAndSettle();

      expect(find.text('30 min'), findsOneWidget);
      expect(find.text('Focus'), findsOneWidget);

      // Re-opening and selecting 15m switches back to Micro
      await tester.tap(durationBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('15m'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply 15m Timer'));
      await tester.pumpAndSettle();

      expect(find.text('15 min'), findsOneWidget);
      expect(find.text('Micro'), findsOneWidget);
    });
  });
}

