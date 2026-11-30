import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/domain/task_selector_filter.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';
import 'package:axis/ui/tasks/widgets/task_selector_picker_shell.dart';

/// Keyboard-safe mobile picker sheet for searching, toggling, and creating task tags.
class TaskTagPickerSheet extends StatefulWidget {
  const TaskTagPickerSheet({
    super.key,
    required this.existingTags,
    required this.selectedTags,
    required this.onToggleTag,
    required this.onAddTag,
    this.isDesktop = false,
  });

  final List<String> existingTags;
  final Set<String> selectedTags;
  final ValueChanged<String> onToggleTag;
  final ValueChanged<String> onAddTag;
  final bool isDesktop;

  static Future<void> show({
    required BuildContext context,
    required List<String> existingTags,
    required Set<String> selectedTags,
    required ValueChanged<String> onToggleTag,
    required ValueChanged<String> onAddTag,
    bool isDesktop = false,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (isDesktop) {
      return showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.65),
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: TaskTagPickerSheet(
              existingTags: existingTags,
              selectedTags: selectedTags,
              onToggleTag: onToggleTag,
              onAddTag: onAddTag,
              isDesktop: true,
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskTagPickerSheet(
        existingTags: existingTags,
        selectedTags: selectedTags,
        onToggleTag: onToggleTag,
        onAddTag: onAddTag,
        isDesktop: false,
      ),
    );
  }

  @override
  State<TaskTagPickerSheet> createState() => _TaskTagPickerSheetState();
}

class _TaskTagPickerSheetState extends State<TaskTagPickerSheet> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  late final Set<String> _localSelected;
  late final List<String> _localExisting;

  @override
  void initState() {
    super.initState();
    _localSelected = Set<String>.from(widget.selectedTags);
    _localExisting = List<String>.from(widget.existingTags);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _handleToggle(String tag) {
    setState(() {
      if (_localSelected.contains(tag)) {
        _localSelected.remove(tag);
      } else {
        _localSelected.add(tag);
      }
    });
    widget.onToggleTag(tag);
  }

  void _handleAddRaw(String raw) {
    final clean = raw.trim().replaceAll('@', '');
    if (clean.isEmpty) return;

    final existingMatch = _localExisting
        .where((t) => t.toLowerCase() == clean.toLowerCase())
        .firstOrNull;
    final tagToUse = existingMatch ?? clean;

    setState(() {
      _localSelected.add(tagToUse);
      if (!_localExisting.contains(tagToUse)) {
        _localExisting.add(tagToUse);
        _localExisting.sort();
      }
      _searchController.clear();
    });
    widget.onAddTag(tagToUse);
  }

  Widget? _buildSelectedStrip() {
    if (_localSelected.isEmpty) return null;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _localSelected.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final tag = _localSelected.elementAt(index);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AxisColors.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AxisColors.primary.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '@$tag',
                  style: const TextStyle(
                    color: AxisColors.primarySoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () => _handleToggle(tag),
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AxisColors.textDim,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    return KeyboardAwarePickerShell(
      title: isArabic ? 'اختر الوسوم' : 'SELECT TAGS',
      accentColor: AxisColors.primary,
      icon: Icons.label_outline_rounded,
      actionLabel: isArabic ? 'تم' : 'Done',
      isDesktop: widget.isDesktop,
      onClose: () => Navigator.of(context).pop(),
      searchBar: PickerSearchField(
        key: const ValueKey('tag_picker_search_field'),
        controller: _searchController,
        focusNode: _searchFocusNode,
        accentColor: AxisColors.primary,
        autofocus: widget.isDesktop,
        hintText: isArabic
            ? 'ابحث أو اكتب اسماً لإنشاء وسم...'
            : 'Search or create tag...',
        onSubmitted: _handleAddRaw,
        trailingAction: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, _) {
            if (value.text.trim().replaceAll('@', '').isEmpty) {
              return const SizedBox.shrink();
            }
            return IconButton(
              icon: const Icon(Icons.add_rounded,
                  size: 20, color: AxisColors.primary),
              tooltip: isArabic ? 'إضافة وسم' : 'Add tag',
              onPressed: () => _handleAddRaw(_searchController.text),
            );
          },
        ),
      ),
      selectedStrip: _buildSelectedStrip(),
      body: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, _) {
          final rawTyped = value.text.trim().replaceAll('@', '');
          final query = rawTyped.toLowerCase();
          final filtered = TaskSelectorFilter.filterTags(
            tags: _localExisting,
            query: rawTyped,
          );
          final exactMatch =
              _localExisting.any((t) => t.toLowerCase() == query);

          final items = <Widget>[];
          if (filtered.isEmpty && query.isEmpty) {
            items.add(
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Text(
                  isArabic
                      ? 'اكتب لإنشاء وسم جديد...'
                      : 'Type to create a new tag...',
                  style: const TextStyle(color: AxisColors.textDim, fontSize: 12),
                ),
              ),
            );
          }

          for (final tag in filtered) {
            final isSelected = _localSelected.contains(tag);
            items.add(
              DropdownOption(
                icon: Icons.label_outline_rounded,
                iconColor: AxisColors.primary,
                title: '@$tag',
                isSelected: isSelected,
                onTap: () => _handleToggle(tag),
              ),
            );
          }

          if (query.isNotEmpty && !exactMatch) {
            items.add(
              DropdownOption(
                icon: Icons.add_rounded,
                iconColor: AxisColors.primary,
                title: isArabic
                    ? 'إضافة وسم "@$rawTyped"'
                    : 'Add tag "@$rawTyped"',
                isAction: true,
                onTap: () => _handleAddRaw(rawTyped),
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
