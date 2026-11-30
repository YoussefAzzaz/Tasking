import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/data/project_repository.dart';
import 'package:axis/domain/task_selector_filter.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';
import 'package:axis/ui/tasks/widgets/task_selector_picker_shell.dart';

/// Parses a `#RRGGBB` project hex string into a [Color] with a safe fallback.
Color parseProjectHexColor(String? hex) {
  if (hex == null || hex.isEmpty) return AxisColors.primary;
  try {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  } catch (_) {
    return AxisColors.primary;
  }
}

/// Keyboard-safe mobile picker sheet for searching, selecting, or creating a task project.
class TaskProjectPickerSheet extends StatefulWidget {
  const TaskProjectPickerSheet({
    super.key,
    required this.existingProjects,
    required this.selectedProject,
    required this.onSelectProject,
    this.isDesktop = false,
  });

  final List<Project> existingProjects;
  final String? selectedProject;
  final ValueChanged<String?> onSelectProject;
  final bool isDesktop;

  static Future<void> show({
    required BuildContext context,
    required List<Project> existingProjects,
    required String? selectedProject,
    required ValueChanged<String?> onSelectProject,
    bool isDesktop = false,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (isDesktop) {
      return showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.65),
        builder: (dialogCtx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: TaskProjectPickerSheet(
              existingProjects: existingProjects,
              selectedProject: selectedProject,
              isDesktop: true,
              onSelectProject: (project) {
                onSelectProject(project);
                Navigator.of(dialogCtx).pop();
              },
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => TaskProjectPickerSheet(
        existingProjects: existingProjects,
        selectedProject: selectedProject,
        isDesktop: false,
        onSelectProject: (project) {
          onSelectProject(project);
          Navigator.of(sheetCtx).pop();
        },
      ),
    );
  }

  @override
  State<TaskProjectPickerSheet> createState() => _TaskProjectPickerSheetState();
}

class _TaskProjectPickerSheetState extends State<TaskProjectPickerSheet> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _submitQuery(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      _searchFocusNode.unfocus();
      return;
    }
    final query = trimmed.toLowerCase();
    if (query == 'inbox') {
      widget.onSelectProject(null);
      return;
    }
    final available = TaskSelectorFilter.filterProjects(
      items: widget.existingProjects,
      idOf: (p) => p.id,
      nameOf: (p) => p.name,
      query: '',
      isFiltering: false,
    );
    final exact =
        available.where((p) => p.name.toLowerCase() == query).firstOrNull;
    widget.onSelectProject(exact?.name ?? trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    return KeyboardAwarePickerShell(
      title: isArabic ? 'اختر المشروع' : 'SELECT PROJECT',
      accentColor: AxisColors.secondary,
      icon: Icons.folder_open_rounded,
      isDesktop: widget.isDesktop,
      onClose: () => Navigator.of(context).pop(),
      searchBar: PickerSearchField(
        key: const ValueKey('project_picker_search_field'),
        controller: _searchController,
        focusNode: _searchFocusNode,
        accentColor: AxisColors.secondary,
        autofocus: widget.isDesktop,
        hintText: isArabic
            ? 'ابحث أو اكتب اسم مشروع جديد...'
            : 'Search or create project...',
        onSubmitted: _submitQuery,
      ),
      body: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, _) {
          final rawTyped = value.text.trim();
          final query = rawTyped.toLowerCase();
          final available = TaskSelectorFilter.filterProjects(
            items: widget.existingProjects,
            idOf: (p) => p.id,
            nameOf: (p) => p.name,
            query: '',
            isFiltering: false,
          );
          final filtered = TaskSelectorFilter.filterProjects(
            items: widget.existingProjects,
            idOf: (p) => p.id,
            nameOf: (p) => p.name,
            query: rawTyped,
            isFiltering: true,
          );
          final showInbox = TaskSelectorFilter.shouldShowInboxOption(
            query: rawTyped,
            isFiltering: true,
          );
          final exactMatch =
              available.any((p) => p.name.toLowerCase() == query);
          final isInboxSelected = widget.selectedProject == null ||
              widget.selectedProject!.isEmpty ||
              widget.selectedProject!.toLowerCase() == 'inbox';

          final items = <Widget>[];
          if (showInbox) {
            items.add(
              DropdownOption(
                icon: Icons.inbox_rounded,
                iconColor: AxisColors.textDim,
                title: isArabic
                    ? 'صندوق الوارد (بدون مشروع)'
                    : 'Inbox (No Project)',
                isSelected: isInboxSelected,
                onTap: () => widget.onSelectProject(null),
              ),
            );
          }

          if (filtered.isEmpty && query.isEmpty) {
            items.add(
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Text(
                  isArabic
                      ? 'لا توجد مشاريع مخصصة بعد. اكتب أعلاه للإنشاء.'
                      : 'No custom projects yet. Type above to create one.',
                  style: const TextStyle(color: AxisColors.textDim, fontSize: 12),
                ),
              ),
            );
          }

          for (final proj in filtered) {
            final isSelected = widget.selectedProject != null &&
                widget.selectedProject!.toLowerCase() ==
                    proj.name.toLowerCase();
            items.add(
              DropdownOption(
                colorDot: parseProjectHexColor(proj.color),
                title: proj.name,
                isSelected: isSelected,
                onTap: () => widget.onSelectProject(proj.name),
              ),
            );
          }

          if (query.isNotEmpty && !exactMatch && query != 'inbox') {
            items.add(
              DropdownOption(
                icon: Icons.add_rounded,
                iconColor: AxisColors.secondary,
                title: isArabic
                    ? 'إنشاء مشروع "$rawTyped"'
                    : 'Create project "$rawTyped"',
                isAction: true,
                onTap: () => widget.onSelectProject(rawTyped),
              ),
            );
          }

          return ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(vertical: 4),
            children: items,
          );
        },
      ),
    );
  }
}
