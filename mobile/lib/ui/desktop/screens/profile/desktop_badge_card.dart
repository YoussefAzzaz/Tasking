import 'package:flutter/material.dart';
import 'package:axis/core/typography.dart';

import '../../../../core/theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../data/mastery_badge_repository.dart';

export 'desktop_badge_detail_dialog.dart';

/// Desktop-tailored mastery badge card with glowing icon plate, tier indicator,
/// milestone description, and progress indicator.
class DesktopBadgeCard extends StatefulWidget {
  const DesktopBadgeCard({
    super.key,
    required this.badge,
    required this.onTap,
  });

  final MasteryBadgeData badge;
  final VoidCallback onTap;

  @override
  State<DesktopBadgeCard> createState() => _DesktopBadgeCardState();
}

class _DesktopBadgeCardState extends State<DesktopBadgeCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context).isArabic;
    final badge = widget.badge;
    final unlocked = badge.isUnlocked;
    final activeColor = unlocked ? badge.color : AxisColors.textDim;
    final currentTier = badge.currentTier;
    final nextTier = badge.nextTier;
    final badgeTitle = badge.localizedTitle(isArabic);
    final badgeSubtitle = badge.localizedSubtitle(isArabic);
    final tierName = currentTier?.localizedName(isArabic, badgeId: badge.id) ??
        (isArabic ? 'مفتوح' : 'Unlocked');
    final tierLabel = unlocked
        ? (isArabic
            ? 'م${currentTier?.tierNumber ?? 1} • $tierName'
            : 'T${currentTier?.tierNumber ?? 1} • $tierName')
        : (isArabic ? 'مقفل' : 'Locked');

    final progressFraction = badge.progress.clamp(0.0, 1.0);
    final String progressText;
    if (unlocked) {
      if (nextTier != null) {
        progressText = '${badge.currentValue}/${nextTier.targetValue}';
      } else {
        progressText = isArabic ? 'الحد الأقصى' : 'MAX';
      }
    } else {
      final firstTarget =
          badge.tiers.isNotEmpty ? badge.tiers.first.targetValue : 1;
      progressText = '${badge.currentValue}/$firstTarget';
    }

    final borderColor = _isHovered
        ? badge.color.withValues(alpha: 0.55)
        : (unlocked
            ? badge.color.withValues(alpha: 0.30)
            : AxisColors.borderSubtle);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          splashColor: badge.color.withValues(alpha: 0.15),
          highlightColor: badge.color.withValues(alpha: 0.08),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: unlocked
                  ? AxisColors.surfaceLowest
                  : AxisColors.surfaceLowest.withValues(alpha: 0.60),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: (unlocked && _isHovered)
                  ? [
                      BoxShadow(
                        color: badge.color.withValues(alpha: 0.20),
                        blurRadius: 10,
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? badge.color.withValues(alpha: 0.14)
                        : AxisColors.surfaceHigh.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: unlocked
                          ? badge.color.withValues(alpha: 0.40)
                          : AxisColors.borderSubtle,
                      width: 1,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        badge.icon,
                        size: 21,
                        color: activeColor,
                      ),
                      if (!unlocked)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Icon(
                            Icons.lock_rounded,
                            size: 10,
                            color: AxisColors.textDim.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              badgeTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AxisFonts.spaceGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: unlocked
                                    ? AxisColors.textHigh
                                    : AxisColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 100),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? badge.color.withValues(alpha: 0.16)
                                    : AxisColors.surfaceHigh
                                        .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: unlocked
                                      ? badge.color.withValues(alpha: 0.35)
                                      : AxisColors.borderSubtle,
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                tierLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AxisFonts.spaceGrotesk(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      unlocked ? badge.color : AxisColors.textDim,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        badgeSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AxisFonts.getFont(
                          'Geist',
                          fontSize: 10.5,
                          color: AxisColors.textDim,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: progressFraction,
                                minHeight: 3.5,
                                backgroundColor: AxisColors.surfaceHigh,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  unlocked
                                      ? badge.color
                                      : AxisColors.primarySoft,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 50),
                            child: Text(
                              progressText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AxisFonts.spaceGrotesk(
                                fontSize: 9.0,
                                fontWeight: FontWeight.w600,
                                color: AxisColors.textDim,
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
        ),
      ),
    );
  }
}
