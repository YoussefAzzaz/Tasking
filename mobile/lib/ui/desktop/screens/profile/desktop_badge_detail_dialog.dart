import 'package:flutter/material.dart';
import 'package:axis/core/typography.dart';

import '../../../../core/theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../data/mastery_badge_repository.dart';

/// Modal dialog presenting badge progression roadmap and tier milestones on desktop.
abstract final class DesktopBadgeDetailDialog {
  static void show(BuildContext context, {required MasteryBadgeData badge}) {
    final isArabic = AppLocalizations.of(context).isArabic;
    final unlocked = badge.isUnlocked;
    final currentTier = badge.currentTier;
    final nextTier = badge.nextTier;
    final badgeTitle = badge.localizedTitle(isArabic);
    final badgeSubtitle = badge.localizedSubtitle(isArabic);
    final categoryName = badge.localizedCategory(isArabic);

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
          decoration: BoxDecoration(
            color: AxisColors.canvasBase,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AxisColors.borderGlass2, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.7),
                blurRadius: 28,
                spreadRadius: 6,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AxisColors.borderSubtle)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(badge.categoryEnum.icon,
                              color: badge.color, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              categoryName.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AxisFonts.spaceGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AxisColors.textHigh,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          size: 18, color: AxisColors.textDim),
                      tooltip: isArabic ? 'إغلاق' : 'Close',
                      onPressed: () => Navigator.of(dialogCtx).pop(),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: badge.color
                                .withValues(alpha: unlocked ? 0.18 : 0.08),
                            border: Border.all(
                              color: badge.color
                                  .withValues(alpha: unlocked ? 0.45 : 0.2),
                              width: 1.5,
                            ),
                            boxShadow: unlocked
                                ? [
                                    BoxShadow(
                                      color: badge.color.withValues(alpha: 0.25),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            badge.icon,
                            color: unlocked ? badge.color : AxisColors.textDim,
                            size: 32,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              badgeTitle,
                              textAlign: TextAlign.center,
                              style: AxisFonts.spaceGrotesk(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AxisColors.textHigh,
                              ),
                            ),
                            if (badgeSubtitle.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                badgeSubtitle,
                                textAlign: TextAlign.center,
                                style: AxisFonts.getFont(
                                  'Geist',
                                  fontSize: 12,
                                  color: AxisColors.textDim,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AxisColors.surfaceLowest,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AxisColors.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  unlocked
                                      ? (nextTier != null
                                          ? (isArabic
                                              ? 'المستوى الحالي: ${currentTier?.localizedName(isArabic, badgeId: badge.id) ?? "مفتوح"}'
                                              : 'Current: ${currentTier?.name ?? "Unlocked"}')
                                          : (isArabic
                                              ? 'أعلى مستوى تم تحقيقه!'
                                              : 'Max Tier Achieved!'))
                                      : (isArabic
                                          ? 'الهدف لفتح الشارة'
                                          : 'Target to Unlock'),
                                  style: AxisFonts.spaceGrotesk(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: unlocked
                                        ? badge.color
                                        : AxisColors.textMuted,
                                  ),
                                ),
                                Text(
                                  nextTier != null
                                      ? '${badge.currentValue} / ${nextTier.targetValue} ${nextTier.localizedUnit(isArabic, badgeId: badge.id)}'
                                      : (isArabic ? 'مكتمل' : 'Completed'),
                                  style: AxisFonts.spaceGrotesk(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AxisColors.textHigh,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: badge.progress.clamp(0.0, 1.0),
                                minHeight: 6,
                                backgroundColor: AxisColors.surfaceHigh,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  unlocked
                                      ? badge.color
                                      : AxisColors.primarySoft,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        isArabic
                            ? 'مسار مستويات الإتقان'
                            : 'MASTERY TIER ROADMAP',
                        style: AxisFonts.spaceGrotesk(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AxisColors.textDim,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final tier in badge.tiers)
                        _buildTierRow(
                          badge: badge,
                          tier: tier,
                          currentTier: currentTier,
                          isArabic: isArabic,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildTierRow({
    required MasteryBadgeData badge,
    required BadgeTier tier,
    required BadgeTier? currentTier,
    required bool isArabic,
  }) {
    final achieved = badge.currentValue >= tier.targetValue;
    final isCurrent = currentTier?.tierNumber == tier.tierNumber;
    final tierName = tier.localizedName(isArabic, badgeId: badge.id);
    final tierDesc = tier.localizedDescription(isArabic, badgeId: badge.id);
    final tierUnit = tier.localizedUnit(isArabic, badgeId: badge.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: achieved
            ? badge.color.withValues(alpha: 0.10)
            : AxisColors.surfaceLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: achieved
              ? badge.color.withValues(alpha: 0.35)
              : AxisColors.borderSubtle,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            achieved ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
            size: 18,
            color: achieved ? badge.color : AxisColors.textDim,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${isArabic ? "مستوى" : "Tier"} ${tier.tierNumber} • $tierName',
                      style: AxisFonts.spaceGrotesk(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: achieved
                            ? AxisColors.textHigh
                            : AxisColors.textMuted,
                      ),
                    ),
                    if (isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: badge.color.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isArabic ? 'الحالي' : 'ACTIVE',
                          style: AxisFonts.spaceGrotesk(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: badge.color,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  tierDesc,
                  style: AxisFonts.getFont(
                    'Geist',
                    fontSize: 11,
                    color: AxisColors.textDim,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${tier.targetValue} $tierUnit',
            style: AxisFonts.spaceGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: achieved ? badge.color : AxisColors.textDim,
            ),
          ),
        ],
      ),
    );
  }
}
