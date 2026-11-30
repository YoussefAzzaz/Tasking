import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/domain/task_selector_filter.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';
import 'package:axis/ui/tasks/widgets/task_tag_picker_sheet.dart';

/// Autocomplete/searchable Tag selector field with chip preview and live-filtered
/// inline dropdown (desktop) or keyboard-safe picker sheet (mobile).
class TagSelectorField extends StatefulWidget {
  const TagSelectorField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.selectedTags,
    required this.existingTags,
    required this.isOpen,
    required this.onOpenChanged,
    required this.onToggleTag,
    required this.onAddCurrentTag,
    this.onAddTag,
    this.usePickerSheet = false,
    this.isDesktop = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Set<String> selectedTags;
  final List<String> existingTags;
  final bool isOpen;
  final ValueChanged<bool> onOpenChanged;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onAddCurrentTag;
  final ValueChanged<String>? onAddTag;
  final bool usePickerSheet;
  final bool isDesktop;

  @override
  State<TagSelectorField> createState() => _TagSelectorFieldState();
}

class _TagSelectorFieldState extends State<TagSelectorField> {
  @override
  void didUpdateWidget(covariant TagSelectorField oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    final rawTyped = rawText.trim().replaceAll('@', '');
    final query = rawTyped.toLowerCase();
    final List<Widget> items = [];

    final filtered = TaskSelectorFilter.filterTags(
      tags: widget.existingTags,
      query: rawTyped,
    );

    if (filtered.isEmpty && query.isEmpty) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            context.isArabic
                ? 'اكتب لإنشاء وسم جديد...'
                : 'Type to create a new tag...',
            style: const TextStyle(color: AxisColors.textDim, fontSize: 12),
          ),
        ),
      );
    }

    for (final tag in filtered) {
      final isSelected = widget.selectedTags.contains(tag);
      items.add(
        DropdownOption(
          icon: Icons.label_outline_rounded,
          iconColor: AxisColors.primary,
          title: '@$tag',
          isSelected: isSelected,
          onTap: () {
            widget.onToggleTag(tag);
            widget.controller.clear();
            widget.onOpenChanged(false);
            widget.focusNode.unfocus();
          },
        ),
      );
    }

    final exactMatch = widget.existingTags.any(
      (t) => t.toLowerCase() == query,
    );
    if (query.isNotEmpty && !exactMatch) {
      items.add(
        DropdownOption(
          icon: Icons.add_rounded,
          iconColor: AxisColors.primary,
          title: context.isArabic
              ? 'إضافة وسم "@$rawTyped"'
              : 'Add tag "@$rawTyped"',
          isAction: true,
          onTap: () {
            widget.onAddCurrentTag();
            widget.onOpenChanged(false);
            widget.focusNode.unfocus();
          },
        ),
      );
    }

    return items;
  }

  Widget _buildSelectedChips() {
    if (widget.selectedTags.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: widget.selectedTags.map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AxisColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AxisColors.primary.withValues(alpha: 0.4),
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
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => widget.onToggleTag(tag),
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
          }).toList(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildMobilePickerTrigger(BuildContext context) {
    final isArabic = context.isArabic;
    final hasTags = widget.selectedTags.isNotEmpty;
    final String buttonLabel;
    if (!hasTags) {
      buttonLabel = isArabic ? 'الوسوم' : 'Tags';
    } else if (widget.selectedTags.length == 1) {
      buttonLabel = '@${widget.selectedTags.first}';
    } else {
      buttonLabel =
          '@${widget.selectedTags.first} +${widget.selectedTags.length - 1}';
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('tag_selector_mobile_trigger'),
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          TaskTagPickerSheet.show(
            context: context,
            existingTags: widget.existingTags,
            selectedTags: widget.selectedTags,
            onToggleTag: widget.onToggleTag,
            isDesktop: widget.isDesktop,
            onAddTag: (tag) {
              if (widget.onAddTag != null) {
                widget.onAddTag!(tag);
              } else {
                widget.controller.text = tag;
                widget.onAddCurrentTag();
              }
            },
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: hasTags
                ? AxisColors.primary.withValues(alpha: 0.18)
                : AxisColors.surfaceHigh.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasTags ? AxisColors.primary : AxisColors.borderSubtle,
              width: hasTags ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.label_outline_rounded,
                size: 17,
                color: hasTags ? AxisColors.primarySoft : AxisColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  buttonLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: hasTags
                            ? AxisColors.textHigh
                            : AxisColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              if (hasTags)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    for (final tag in List<String>.from(widget.selectedTags)) {
                      widget.onToggleTag(tag);
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AxisColors.textMuted,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.unfold_more_rounded,
                  color: AxisColors.textDim,
                  size: 17,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.usePickerSheet) {
      return _buildMobilePickerTrigger(context);
    }

    // Root cause: previously TagSelectorField was a StatelessWidget whose onChanged
    // only fired when `!isOpen`, so typing while open never rebuilt the dropdown or `+` button.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, textValue, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldLabel(label: context.isArabic ? 'الوسوم' : 'TAGS'),
            _buildSelectedChips(),
            Container(
              decoration: BoxDecoration(
                color: AxisColors.surfaceHigh.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isOpen
                      ? AxisColors.primary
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
                cursorColor: AxisColors.primary,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).isArabic
                      ? 'اختر أو اكتب اسم الوسم...'
                      : 'Select or write tag name...',
                  hintStyle:
                      const TextStyle(color: AxisColors.textDim, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  prefixIcon: const Icon(Icons.label_outline_rounded,
                      size: 18, color: AxisColors.primary),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (textValue.text.trim().replaceAll('@', '').isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.add_rounded,
                              size: 20, color: AxisColors.primary),
                          tooltip:
                              context.isArabic ? 'إضافة وسم' : 'Add tag',
                          onPressed: widget.onAddCurrentTag,
                        ),
                      IconButton(
                        tooltip:
                            context.isArabic ? 'عرض الوسوم' : 'Toggle tags',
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
                onSubmitted: (_) => widget.onAddCurrentTag(),
                onChanged: (_) {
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
                    color: AxisColors.primary.withValues(alpha: 0.35),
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
