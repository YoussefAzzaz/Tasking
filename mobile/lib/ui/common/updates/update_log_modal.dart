import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/ui/common/updates/update_log_entries.dart';

/// Cyber-styled system update log dialog presenting all enhancements,
/// fixes, and features completed and active in the current version.
class UpdateLogModal extends StatelessWidget {
  const UpdateLogModal({
    super.key,
    this.currentVersion = '1.3.7',
    this.buildNumber = 32,
    this.onCheckForUpdates,
  });

  final String currentVersion;
  final int buildNumber;
  final VoidCallback? onCheckForUpdates;

  static Future<void> show(
    BuildContext context, {
    String currentVersion = '1.3.7',
    int buildNumber = 32,
    VoidCallback? onCheckForUpdates,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => UpdateLogModal(
        currentVersion: currentVersion,
        buildNumber: buildNumber,
        onCheckForUpdates: onCheckForUpdates,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    const categories = axisUpdateLogCategories;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        decoration: BoxDecoration(
          color: const Color(0xFF090E17),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AxisColors.borderSubtle, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 36,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AxisColors.borderSubtle)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AxisColors.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AxisColors.primary.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.history_rounded, color: AxisColors.primarySoft, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                isAr ? 'سجل التحديثات' : 'UPDATE LOG',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AxisFonts.spaceGrotesk(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: isAr ? 0.0 : 0.8,
                                  color: AxisColors.textHigh,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AxisColors.tertiary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AxisColors.tertiary.withValues(alpha: 0.38)),
                              ),
                              child: Text(
                                'v$currentVersion',
                                style: AxisFonts.jetBrainsMono(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: AxisColors.tertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isAr
                              ? 'التحسينات والميزات المفعلة في الإصدار الحالي'
                              : 'Improvements & features active in this release',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AxisFonts.spaceGrotesk(
                            fontSize: 11,
                            color: AxisColors.textDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20, color: AxisColors.textDim),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, catIndex) =>
                    _UpdateCategoryCard(cat: categories[catIndex], isAr: isAr),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AxisColors.borderSubtle)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified_rounded, size: 14, color: AxisColors.tertiary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          isAr
                              ? 'الإصدار الحالي مثبت ومفعّل (v$currentVersion)'
                              : 'Current version active & verified (v$currentVersion)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AxisFonts.spaceGrotesk(
                            fontSize: 11,
                            color: AxisColors.textDim,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (onCheckForUpdates != null) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              onCheckForUpdates!();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AxisColors.primarySoft,
                              backgroundColor: AxisColors.primary.withValues(alpha: 0.1),
                              side: BorderSide(color: AxisColors.primary.withValues(alpha: 0.35)),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 15),
                            label: Text(
                              isAr ? 'فحص التحديثات' : 'Check Updates',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AxisFonts.spaceGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: AxisColors.surfaceHigh,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            isAr ? 'إغلاق' : 'Close',
                            style: AxisFonts.spaceGrotesk(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateCategoryCard extends StatelessWidget {
  const _UpdateCategoryCard({required this.cat, required this.isAr});

  final UpdateCategory cat;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AxisColors.surfaceLowest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cat.color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(cat.icon, size: 16, color: cat.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isAr ? cat.titleAr : cat.titleEn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AxisFonts.spaceGrotesk(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: cat.color,
                    letterSpacing: isAr ? 0.0 : 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...cat.items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AxisColors.tertiary.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr ? item.titleAr : item.titleEn,
                          style: AxisFonts.spaceGrotesk(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AxisColors.textHigh,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isAr ? item.descAr : item.descEn,
                          style: AxisFonts.spaceGrotesk(
                            fontSize: 11,
                            color: AxisColors.textMuted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
