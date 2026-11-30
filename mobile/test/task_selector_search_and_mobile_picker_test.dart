import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/data/project_repository.dart';
import 'package:axis/domain/task_selector_filter.dart';
import 'package:axis/ui/tasks/create_task_sheet.dart';
import 'package:axis/ui/tasks/widgets/task_project_picker_sheet.dart';
import 'package:axis/ui/tasks/widgets/task_tag_picker_sheet.dart';

Widget _wrapTestApp(
  Widget child, {
  Locale locale = const Locale('en'),
  Size size = const Size(390, 780),
  EdgeInsets viewInsets = EdgeInsets.zero,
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
        viewInsets: viewInsets,
        padding: const EdgeInsets.only(top: 24),
      ),
      child: appChild!,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  group('TaskSelectorFilter Domain Unit Tests', () {
    final sampleProjects = [
      Project(id: 'work', name: 'Work'),
      Project(id: 'p1', name: 'Dev'),
      Project(id: 'p2', name: 'Mobile Dev'),
      Project(id: 'p3', name: 'Design System'),
      Project(id: 'p4', name: 'Fitness'),
    ];

    test('filters projects case-insensitively with prefix priority even on exact match', () {
      final result = TaskSelectorFilter.filterProjects(
        items: sampleProjects,
        idOf: (p) => p.id,
        nameOf: (p) => p.name,
        query: 'dev',
        isFiltering: true,
      );

      expect(result.map((p) => p.name).toList(), ['Dev', 'Mobile Dev']);
    });

    test('shows all non-legacy projects when reopening an unedited selection', () {
      final result = TaskSelectorFilter.filterProjects(
        items: sampleProjects,
        idOf: (p) => p.id,
        nameOf: (p) => p.name,
        query: 'Dev',
        isFiltering: false,
        selectedProject: 'Dev',
      );

      expect(
        result.map((p) => p.name).toList(),
        ['Dev', 'Mobile Dev', 'Design System', 'Fitness'],
      );
    });

    test('hides Inbox option when searching for unrelated project name', () {
      expect(
        TaskSelectorFilter.shouldShowInboxOption(
          query: 'fit',
          isFiltering: true,
        ),
        isFalse,
      );
      expect(
        TaskSelectorFilter.shouldShowInboxOption(
          query: 'inb',
          isFiltering: true,
        ),
        isTrue,
      );
    });

    test('filters tags ignoring @ prefix and prioritizes prefix matches', () {
      final result = TaskSelectorFilter.filterTags(
        tags: const ['research', 'api', 'rapid', 'design'],
        query: '@ap',
      );

      expect(result, ['api', 'rapid']);
    });
  });

  group('Inline Search Regression Tests (Desktop / Standalone)', () {
    testWidgets('ProjectSelectorField filters live while open without breaking typed text',
        (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      bool isOpen = true;
      String? selected;
      final projects = [
        Project(id: 'p1', name: 'Alpha App', color: '#6366F1'),
        Project(id: 'p2', name: 'Backend API', color: '#0EA5E9'),
        Project(id: 'p3', name: 'Design', color: '#10B981'),
      ];

      await tester.pumpWidget(
        _wrapTestApp(
          StatefulBuilder(
            builder: (context, setState) => ProjectSelectorField(
              controller: controller,
              focusNode: focusNode,
              selectedProject: selected,
              existingProjects: projects,
              isOpen: isOpen,
              onOpenChanged: (open) => setState(() => isOpen = open),
              onSelectProject: (p) => setState(() {
                selected = p;
                final next = p ?? '';
                if (controller.text != next) {
                  controller.value = TextEditingValue(
                    text: next,
                    selection: TextSelection.collapsed(offset: next.length),
                  );
                }
              }),
              onClear: () => setState(() {
                selected = null;
                controller.clear();
              }),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially all projects and Inbox are visible
      expect(find.text('Inbox (No Project)'), findsOneWidget);
      expect(find.text('Alpha App'), findsOneWidget);
      expect(find.text('Backend API'), findsOneWidget);
      expect(find.text('Design'), findsOneWidget);

      // Typing "back" filters live to Backend API + quick-create action
      await tester.enterText(find.byType(TextField), 'back');
      await tester.pump();

      expect(controller.text, 'back');
      expect(find.text('Backend API'), findsOneWidget);
      expect(find.text('Create project "back"'), findsOneWidget);
      expect(find.text('Alpha App'), findsNothing);
      expect(find.text('Design'), findsNothing);
      expect(find.text('Inbox (No Project)'), findsNothing);

      // Tapping filtered project selects it cleanly
      await tester.tap(find.text('Backend API'));
      await tester.pumpAndSettle();

      expect(selected, 'Backend API');
      expect(controller.text, 'Backend API');
      expect(isOpen, isFalse);
    });

    testWidgets('TagSelectorField filters live while dropdown is already open',
        (tester) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      bool isOpen = true;
      final selectedTags = <String>{};
      final existingTags = ['backend', 'frontend', 'design', 'devops'];

      await tester.pumpWidget(
        _wrapTestApp(
          StatefulBuilder(
            builder: (context, setState) => TagSelectorField(
              controller: controller,
              focusNode: focusNode,
              selectedTags: selectedTags,
              existingTags: existingTags,
              isOpen: isOpen,
              onOpenChanged: (open) => setState(() => isOpen = open),
              onToggleTag: (tag) => setState(() {
                if (selectedTags.contains(tag)) {
                  selectedTags.remove(tag);
                } else {
                  selectedTags.add(tag);
                }
              }),
              onAddCurrentTag: () => setState(() {
                final clean = controller.text.trim().replaceAll('@', '');
                if (clean.isNotEmpty) {
                  selectedTags.add(clean);
                  if (!existingTags.contains(clean)) existingTags.add(clean);
                  controller.clear();
                }
              }),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('@backend'), findsOneWidget);
      expect(find.text('@frontend'), findsOneWidget);
      expect(find.text('@design'), findsOneWidget);
      expect(find.text('@devops'), findsOneWidget);

      // Type "de" while dropdown is already open -> filters live to @design & @devops
      await tester.enterText(find.byType(TextField), 'de');
      await tester.pump();

      expect(find.text('@design'), findsOneWidget);
      expect(find.text('@devops'), findsOneWidget);
      expect(find.text('Add tag "@de"'), findsOneWidget);
      expect(find.text('@backend'), findsNothing);
      expect(find.text('@frontend'), findsNothing);

      // Tap Add tag action -> adds @de chip
      await tester.tap(find.text('Add tag "@de"'));
      await tester.pumpAndSettle();

      expect(selectedTags, contains('de'));
    });
  });

  group('Mobile Keyboard-Safe Picker Sheet Tests', () {
    testWidgets('Mobile Project picker keeps options visible above a 320px keyboard and searches live',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      String? selected;
      final projects = [
        Project(id: 'p1', name: 'Axis Mobile', color: '#6366F1'),
        Project(id: 'p2', name: 'Cloud Sync', color: '#0EA5E9'),
        Project(id: 'p3', name: 'Marketing Plan', color: '#10B981'),
      ];

      const keyboardHeight = 320.0;
      const screenHeight = 780.0;

      await tester.pumpWidget(
        _wrapTestApp(
          size: const Size(390, screenHeight),
          viewInsets: const EdgeInsets.only(bottom: keyboardHeight),
          StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.bottomCenter,
              child: ProjectSelectorField(
                controller: controller,
                focusNode: focusNode,
                selectedProject: selected,
                existingProjects: projects,
                isOpen: false,
                usePickerSheet: true,
                onOpenChanged: (_) {},
                onSelectProject: (p) => setState(() {
                  selected = p;
                  controller.text = p ?? '';
                }),
                onClear: () => setState(() {
                  selected = null;
                  controller.clear();
                }),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap the mobile project field trigger
      await tester.tap(find.byKey(const ValueKey('project_selector_mobile_trigger')));
      await tester.pumpAndSettle();

      expect(find.byType(TaskProjectPickerSheet), findsOneWidget);
      expect(find.text('Axis Mobile'), findsOneWidget);
      expect(find.text('Cloud Sync'), findsOneWidget);
      expect(find.text('Marketing Plan'), findsOneWidget);

      // Verify options sit completely above the 320px keyboard area (y <= 460)
      final optionRect = tester.getRect(find.text('Cloud Sync'));
      expect(optionRect.bottom, lessThanOrEqualTo(screenHeight - keyboardHeight));

      // Search inside the mobile picker sheet
      await tester.enterText(
        find.byKey(const ValueKey('project_picker_search_field')),
        'cloud',
      );
      await tester.pump();

      expect(find.text('Cloud Sync'), findsOneWidget);
      expect(find.text('Axis Mobile'), findsNothing);
      expect(find.text('Marketing Plan'), findsNothing);

      final filteredRect = tester.getRect(find.text('Cloud Sync'));
      expect(filteredRect.bottom, lessThanOrEqualTo(screenHeight - keyboardHeight));

      // Tap Cloud Sync -> selects and closes picker sheet
      await tester.tap(find.text('Cloud Sync'));
      await tester.pumpAndSettle();

      expect(find.byType(TaskProjectPickerSheet), findsNothing);
      expect(selected, 'Cloud Sync');
    });

    testWidgets('Mobile Tag picker keeps options visible above a 320px keyboard, searches live, and supports multi-select',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      final selectedTags = <String>{};
      final existingTags = ['alpha', 'beta', 'release', 'sprint'];

      const keyboardHeight = 320.0;
      const screenHeight = 780.0;

      await tester.pumpWidget(
        _wrapTestApp(
          size: const Size(390, screenHeight),
          viewInsets: const EdgeInsets.only(bottom: keyboardHeight),
          StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.bottomCenter,
              child: TagSelectorField(
                controller: controller,
                focusNode: focusNode,
                selectedTags: selectedTags,
                existingTags: existingTags,
                isOpen: false,
                usePickerSheet: true,
                onOpenChanged: (_) {},
                onToggleTag: (tag) => setState(() {
                  if (selectedTags.contains(tag)) {
                    selectedTags.remove(tag);
                  } else {
                    selectedTags.add(tag);
                  }
                }),
                onAddCurrentTag: () {},
                onAddTag: (tag) => setState(() {
                  selectedTags.add(tag);
                  if (!existingTags.contains(tag)) existingTags.add(tag);
                }),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('tag_selector_mobile_trigger')));
      await tester.pumpAndSettle();

      expect(find.byType(TaskTagPickerSheet), findsOneWidget);
      expect(find.text('@release'), findsOneWidget);

      // Verify tag option is fully above the 320px keyboard
      final tagRect = tester.getRect(find.text('@release'));
      expect(tagRect.bottom, lessThanOrEqualTo(screenHeight - keyboardHeight));

      // Search for "rel"
      await tester.enterText(
        find.byKey(const ValueKey('tag_picker_search_field')),
        'rel',
      );
      await tester.pump();

      expect(find.text('@release'), findsOneWidget);
      expect(find.text('@alpha'), findsNothing);
      expect(find.text('Add tag "@rel"'), findsOneWidget);

      // Select @release and keep picker open for multi-select
      await tester.tap(find.text('@release'));
      await tester.pump();
      expect(selectedTags, contains('release'));
      expect(find.byType(TaskTagPickerSheet), findsOneWidget);

      // Tap Done to close
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.byType(TaskTagPickerSheet), findsNothing);
      expect(find.text('@release'), findsOneWidget);
    });

    testWidgets('Mobile CreateTaskSheet displays Project and Tags as side-by-side buttons whose text updates on selection',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapTestApp(
          CreateTaskSheet(
            isDesktop: false,
            onTaskCreated: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final projectBtn =
          find.byKey(const ValueKey('project_selector_mobile_trigger'));
      final tagBtn =
          find.byKey(const ValueKey('tag_selector_mobile_trigger'));
      await tester.ensureVisible(projectBtn);
      await tester.pumpAndSettle();

      // Side-by-side horizontal alignment with crisp button labels
      final projRect = tester.getRect(projectBtn);
      final tagRect = tester.getRect(tagBtn);
      expect((projRect.top - tagRect.top).abs(), lessThan(2.0));
      expect(tagRect.left, greaterThan(projRect.right));
      expect(find.text('Project'), findsOneWidget);
      expect(find.text('Tags'), findsOneWidget);

      // Select a newly typed project -> Project button text updates to selection
      await tester.tap(projectBtn);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('project_picker_search_field')),
        'Semester Fall',
      );
      await tester.pump();
      await tester.tap(find.text('Create project "Semester Fall"'));
      await tester.pumpAndSettle();
      expect(find.text('Semester Fall'), findsOneWidget);

      // Add a tag -> Tags button text updates to @study
      await tester.tap(tagBtn);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('tag_picker_search_field')),
        'study',
      );
      await tester.pump();
      await tester.tap(find.text('Add tag "@study"'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('@study'), findsOneWidget);
    });

    testWidgets('Mobile CreateTaskSheet opens keyboard-safe project and tag pickers in Arabic RTL',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapTestApp(
          CreateTaskSheet(
            isDesktop: false,
            onTaskCreated: () {},
          ),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      final projectTrigger =
          find.byKey(const ValueKey('project_selector_mobile_trigger'));
      await tester.ensureVisible(projectTrigger);
      await tester.tap(projectTrigger);
      await tester.pumpAndSettle();

      expect(find.text('اختر المشروع'), findsOneWidget);
      expect(find.text('صندوق الوارد (بدون مشروع)'), findsOneWidget);

      await tester.tap(find.byTooltip('إغلاق'));
      await tester.pumpAndSettle();

      final tagTrigger =
          find.byKey(const ValueKey('tag_selector_mobile_trigger'));
      await tester.ensureVisible(tagTrigger);
      await tester.tap(tagTrigger);
      await tester.pumpAndSettle();

      expect(find.text('اختر الوسوم'), findsOneWidget);
      expect(find.text('تم'), findsOneWidget);
    });
  });
}
