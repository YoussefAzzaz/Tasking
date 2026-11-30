import 'package:flutter/material.dart';
import 'package:axis/core/typography.dart';
import '../../../../core/theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../core/desktop_layout.dart';

/// Active pane when [JournalVaultScreen] adapts to compact or medium desktop widths.
enum JournalPaneView { vault, editor, preview }

/// Responsive multi-breakpoint workspace container for Journal Vault.
/// - Wide (>= 1060px): 3-pane split (Navigator | Editor | Preview)
/// - Medium (720..1059px): 2-pane split (Navigator | Editor/Preview switcher)
/// - Compact (< 720px): 1-pane view with Vault/Editor/Preview switcher
class JournalResponsiveWorkspace extends StatelessWidget {
  const JournalResponsiveWorkspace({
    super.key,
    required this.maxWidth,
    required this.compactPane,
    required this.mediumShowPreview,
    required this.onCompactPaneSelected,
    required this.onMediumShowPreviewChanged,
    required this.navigatorBuilder,
    required this.editorBuilder,
    required this.previewBuilder,
  });

  final double maxWidth;
  final JournalPaneView compactPane;
  final bool mediumShowPreview;
  final ValueChanged<JournalPaneView> onCompactPaneSelected;
  final ValueChanged<bool> onMediumShowPreviewChanged;
  final WidgetBuilder navigatorBuilder;
  final WidgetBuilder editorBuilder;
  final WidgetBuilder previewBuilder;

  @override
  Widget build(BuildContext context) {
    // Root cause: always rendering all 3 panes side-by-side squeezed Navigator,
    // Editor, and Preview into unusable <200px strips on narrower desktop sizes.
    if (maxWidth >= 1060) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: navigatorBuilder(context)),
          const SizedBox(width: DesktopLayout.sectionSpacing),
          Expanded(flex: 4, child: editorBuilder(context)),
          const SizedBox(width: DesktopLayout.sectionSpacing),
          Expanded(flex: 4, child: previewBuilder(context)),
        ],
      );
    }

    if (maxWidth >= 720) {
      final mediumActive =
          mediumShowPreview ? JournalPaneView.preview : JournalPaneView.editor;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 4, child: navigatorBuilder(context)),
          const SizedBox(width: 14),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                JournalPaneSwitcher(
                  activePane: mediumActive,
                  includeVault: false,
                  onPaneSelected: (pane) =>
                      onMediumShowPreviewChanged(pane == JournalPaneView.preview),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: mediumShowPreview
                      ? previewBuilder(context)
                      : editorBuilder(context),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JournalPaneSwitcher(
          activePane: compactPane,
          includeVault: true,
          onPaneSelected: onCompactPaneSelected,
        ),
        const SizedBox(height: 10),
        Expanded(
          child: switch (compactPane) {
            JournalPaneView.vault => navigatorBuilder(context),
            JournalPaneView.editor => editorBuilder(context),
            JournalPaneView.preview => previewBuilder(context),
          },
        ),
      ],
    );
  }
}

/// Segmented pane switcher shown on medium (Editor/Preview) and compact
/// (Vault/Editor/Preview) Journal Vault layouts.
class JournalPaneSwitcher extends StatelessWidget {
  const JournalPaneSwitcher({
    super.key,
    required this.activePane,
    required this.includeVault,
    required this.onPaneSelected,
  });

  final JournalPaneView activePane;
  final bool includeVault;
  final ValueChanged<JournalPaneView> onPaneSelected;

  @override
  Widget build(BuildContext context) {
    final isAr = AppLocalizations.of(context).isArabic;
    final items = <(JournalPaneView, String, IconData)>[
      if (includeVault)
        (
          JournalPaneView.vault,
          isAr ? 'الخزينة' : 'Vault',
          Icons.folder_open_rounded,
        ),
      (
        JournalPaneView.editor,
        isAr ? 'المحرر' : 'Editor',
        Icons.edit_note_rounded,
      ),
      (
        JournalPaneView.preview,
        isAr ? 'المعاينة' : 'Preview',
        Icons.visibility_outlined,
      ),
    ];

    return Container(
      key: const ValueKey('journal_pane_switcher'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AxisColors.surfaceLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AxisColors.borderSubtle, width: 1),
      ),
      child: Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _SwitcherButton(
                key: ValueKey('journal_pane_tab_${items[i].$1.name}'),
                label: items[i].$2,
                icon: items[i].$3,
                isSelected: activePane == items[i].$1,
                onTap: () => onPaneSelected(items[i].$1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SwitcherButton extends StatelessWidget {
  const _SwitcherButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? AxisColors.primary.withValues(alpha: 0.22)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: isSelected ? AxisColors.primary : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? AxisColors.primarySoft : AxisColors.textMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AxisFonts.spaceGrotesk(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AxisColors.textHigh : AxisColors.textMuted,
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
