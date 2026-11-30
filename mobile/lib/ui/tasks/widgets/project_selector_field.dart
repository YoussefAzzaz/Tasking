import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/data/project_repository.dart';
import 'package:axis/domain/task_selector_filter.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';
import 'package:axis/ui/tasks/widgets/task_project_picker_sheet.dart';

/// Autocomplete/searchable Project selector field with live-filtered inline dropdown
/// (desktop) or keyboard-safe picker sheet (mobile).
class ProjectSelectorField extends StatefulWidget {
  const ProjectSelectorField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.selectedProject,
    required this.existingProjects,
    required this.isOpen,
    required this.onOpenChanged,
    required this.onSelectProject,
    required this.onClear,
    this.usePickerSheet = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? selectedProject;
  final List<Project> existingProjects;
  final bool isOpen;
  final ValueChanged<bool> onOpenChanged;
  final ValueChanged<String?> onSelectProject;
  final VoidCallback onClear;
  final bool usePickerSheet;

  @override
  State<ProjectSelectorField> createState() => _ProjectSelectorFieldState();
}

class _ProjectSelectorFieldState extends State<ProjectSelectorField> {
  bool _isFiltering = false;

  @override
  void didUpdateWidget(covariant ProjectSelectorField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isOpen && oldWidget.isOpen) {
      _isFiltering = false;
    }
    if (widget.isOpen && !oldWidget.isOpen && !widget.usePickerSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    }
  }

  List<Widget> _buildDropdownItems(BuildContext context, String rawText) {
    final rawTyped = rawText.trim();
    final query = rawTyped.toLowerCase();
    final List<Widget> items = [];

    final availableProjects = TaskSelectorFilter.filterProjects(
      items: widget.existingProjects,
      idOf: (p) => p.id,
      nameOf: (p) => p.name,
      query: '',
      isFiltering: false,
    );
    final exactMatch = availableProjects.any(
      (p) => p.name.toLowerCase() == query,
    );

    // Root cause: previously `exactMatch` bypassed search filtering and Inbox was
    // unconditionally prepended, so typing a project name failed to filter options.
    final showInbox = TaskSelectorFilter.shouldShowInboxOption(
      query: rawTyped,
      isFiltering: _isFiltering,
      selectedProject: widget.selectedProject,
    );
    if (showInbox) {
      final isInboxSelected = widget.selectedProject == null ||
          widget.selectedProject!.isEmpty ||
          widget.selectedProject!.toLowerCase() == 'inbox';
      items.add(
        DropdownOption(
          icon: Icons.inbox_rounded,
          iconColor: AxisColors.textDim,
          title: context.isArabic
              ? 'صندوق الوارد (بدون مشروع)'
              : 'Inbox (No Project)',
          isSelected: isInboxSelected,
          onTap: () {
            setState(() => _isFiltering = false);
            widget.onSelectProject(null);
            widget.onOpenChanged(false);
            widget.focusNode.unfocus();
          },
        ),
      );
    }

    final filtered = TaskSelectorFilter.filterProjects(
      items: widget.existingProjects,
      idOf: (p) => p.id,
      nameOf: (p) => p.name,
      query: rawTyped,
      isFiltering: _isFiltering,
      selectedProject: widget.selectedProject,
    );

    if (filtered.isEmpty && query.isEmpty) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            context.isArabic
                ? 'لا توجد مشاريع مخصصة بعد. اكتب أعلاه للإنشاء.'
                : 'No custom projects yet. Type above to create one.',
            style: const TextStyle(color: AxisColors.textDim, fontSize: 12),
          ),
        ),
      );
    }

    for (final proj in filtered) {
      final isSelected = widget.selectedProject != null &&
          widget.selectedProject!.toLowerCase() == proj.name.toLowerCase();
      final color = parseProjectHexColor(proj.color);
      items.add(
        DropdownOption(
          colorDot: color,
          title: proj.name,
          isSelected: isSelected,
          onTap: () {
            setState(() => _isFiltering = false);
            widget.onSelectProject(proj.name);
            widget.onOpenChanged(false);
            widget.focusNode.unfocus();
          },
        ),
      );
    }

    if (query.isNotEmpty && !exactMatch && query != 'inbox') {
      items.add(
        DropdownOption(
          icon: Icons.add_rounded,
          iconColor: AxisColors.secondary,
          title: context.isArabic
              ? 'إنشاء مشروع "$rawTyped"'
              : 'Create project "$rawTyped"',
          isAction: true,
          onTap: () {
            setState(() => _isFiltering = false);
            widget.onSelectProject(rawTyped);
            widget.onOpenChanged(false);
            widget.focusNode.unfocus();
          },
        ),
      );
    }

    return items;
  }

  Widget _buildMobilePickerTrigger(BuildContext context) {
    final isArabic = context.isArabic;
    final displayText = (widget.selectedProject?.trim().isNotEmpty == true)
        ? widget.selectedProject!.trim()
        : widget.controller.text.trim();
    final hasValue = displayText.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label: isArabic ? 'المشروع' : 'PROJECT'),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('project_selector_mobile_trigger'),
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              TaskProjectPickerSheet.show(
                context: context,
                existingProjects: widget.existingProjects,
                selectedProject: widget.selectedProject,
                onSelectProject: widget.onSelectProject,
              );
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
              decoration: BoxDecoration(
                color: AxisColors.surfaceHigh.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasValue
                      ? AxisColors.secondary.withValues(alpha: 0.6)
                      : AxisColors.borderSubtle,
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.folder_open_rounded,
                    size: 18,
                    color: AxisColors.secondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      hasValue
                          ? displayText
                          : (isArabic
                              ? 'اختر أو اكتب اسم المشروع...'
                              : 'Select or write project name...'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: hasValue
                                ? AxisColors.textHigh
                                : AxisColors.textDim,
                            fontSize: hasValue ? null : 13,
                          ),
                    ),
                  ),
                  if (hasValue)
                    IconButton(
                      tooltip: isArabic ? 'مسح المشروع' : 'Clear project',
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AxisColors.textDim,
                      ),
                      onPressed: widget.onClear,
                    ),
                  const Padding(
                    padding: EdgeInsetsDirectional.only(end: 10),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AxisColors.textDim,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.usePickerSheet) {
      return _buildMobilePickerTrigger(context);
    }

    // Root cause: subscribing via ValueListenableBuilder ensures live search
    // filtering and the clear button rebuild on every keystroke without
    // mutating controller.text inside onChanged (which reset selection/IME).
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, textValue, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(label: context.isArabic ? 'المشروع' : 'PROJECT'),
            Container(
              decoration: BoxDecoration(
                color: AxisColors.surfaceHigh.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isOpen
                      ? AxisColors.secondary
                      : AxisColors.borderSubtle,
                  width: widget.isOpen ? 1.5 : 1.0,
                ),
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                autofocus: false,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AxisColors.textHigh,
                    ),
                cursorColor: AxisColors.secondary,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).isArabic
                      ? 'اختر أو اكتب اسم المشروع...'
                      : 'Select or write project name...',
                  hintStyle:
                      const TextStyle(color: AxisColors.textDim, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  prefixIcon: const Icon(Icons.folder_open_rounded,
                      size: 18, color: AxisColors.secondary),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (textValue.text.isNotEmpty)
                        IconButton(
                          tooltip: context.isArabic ? 'مسح' : 'Clear',
                          icon: const Icon(Icons.close_rounded,
                              size: 16, color: AxisColors.textDim),
                          onPressed: () {
                            setState(() => _isFiltering = false);
                            widget.onClear();
                          },
                        ),
                      IconButton(
                        tooltip: context.isArabic
                            ? 'عرض المشاريع'
                            : 'Toggle projects',
                        icon: Icon(
                          widget.isOpen
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AxisColors.textDim,
                          size: 20,
                        ),
                        onPressed: () => widget.onOpenChanged(!widget.isOpen),
                      ),
                    ],
                  ),
                ),
                onTap: () => widget.onOpenChanged(true),
                onChanged: (text) {
                  if (!_isFiltering) {
                    setState(() => _isFiltering = true);
                  }
                  if (text.trim().isEmpty && widget.selectedProject != null) {
                    widget.onSelectProject(null);
                  }
                  if (!widget.isOpen) widget.onOpenChanged(true);
                },
              ),
            ),
            if (widget.isOpen) ...[
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(maxHeight: 180),
                decoration: BoxDecoration(
                  color: AxisColors.surfaceLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AxisColors.secondary.withValues(alpha: 0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    children: _buildDropdownItems(context, textValue.text),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
