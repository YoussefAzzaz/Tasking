import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/widgets.dart';

/// Shared keyboard-aware modal bottom sheet shell for mobile task pickers.
///
/// Pins the search bar at the top and sizes the [Expanded] options list cleanly
/// above [MediaQueryData.viewInsets] so the mobile soft keyboard never hides options.
class KeyboardAwarePickerShell extends StatelessWidget {
  const KeyboardAwarePickerShell({
    super.key,
    required this.title,
    required this.accentColor,
    required this.icon,
    required this.onClose,
    required this.searchBar,
    required this.body,
    this.actionLabel,
    this.selectedStrip,
  });

  final String title;
  final Color accentColor;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback onClose;
  final Widget searchBar;
  final Widget? selectedStrip;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final keyboardInset = mq.viewInsets.bottom;
    final topSafe = mq.padding.top;
    // Root cause: inline dropdowns below bottom-positioned fields were covered by
    // the mobile soft keyboard. Pinning the search bar at the top of a keyboard-aware
    // sheet keeps the Expanded options list fully visible above viewInsets.bottom.
    final maxAvailable = (mq.size.height - keyboardInset - topSafe - 16)
        .clamp(220.0, mq.size.height * 0.85);
    final targetHeight = keyboardInset > 0
        ? maxAvailable
        : (mq.size.height * 0.68).clamp(300.0, maxAvailable);

    return ModalSheetScaffold(
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: Container(
          height: targetHeight,
          decoration: BoxDecoration(
            color: const Color(0xF50D1524),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 28,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ModalSheetTopBar(
                onTap: onClose,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AxisColors.borderGlass2,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(icon, color: accentColor, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: AxisColors.textHigh,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                            ),
                          ),
                          if (actionLabel != null)
                            TextButton(
                              onPressed: onClose,
                              style: TextButton.styleFrom(
                                foregroundColor: accentColor,
                                minimumSize: const Size(48, 44),
                              ),
                              child: Text(
                                actionLabel!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          else
                            IconButton(
                              tooltip: context.isArabic ? 'إغلاق' : 'Close',
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AxisColors.textMuted,
                                size: 22,
                              ),
                              onPressed: onClose,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(color: AxisColors.borderSubtle, height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: searchBar,
              ),
              if (selectedStrip != null) ...[
                selectedStrip!,
                const SizedBox(height: 8),
              ],
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  decoration: BoxDecoration(
                    color: AxisColors.surfaceLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AxisColors.borderSubtle,
                      width: 1.0,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Search / quick-create text input pinned at the top of [KeyboardAwarePickerShell].
class PickerSearchField extends StatelessWidget {
  const PickerSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.accentColor,
    required this.hintText,
    required this.onSubmitted,
    this.trailingAction,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Color accentColor;
  final String hintText;
  final ValueChanged<String> onSubmitted;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AxisColors.surfaceHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: false,
            textInputAction: TextInputAction.done,
            onSubmitted: onSubmitted,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AxisColors.textHigh,
                ),
            cursorColor: accentColor,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(color: AxisColors.textDim, fontSize: 13),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              prefixIcon:
                  Icon(Icons.search_rounded, size: 18, color: accentColor),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?trailingAction,
                  if (value.text.isNotEmpty)
                    IconButton(
                      tooltip: context.isArabic ? 'مسح' : 'Clear',
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AxisColors.textDim,
                      ),
                      onPressed: controller.clear,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
