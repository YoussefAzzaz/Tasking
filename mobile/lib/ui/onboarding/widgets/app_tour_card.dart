import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Settings entry that replays the first-run product tour (mobile Me screen and
/// desktop profile). Replays never touch the stored "tour seen" decision.
class AppTourCard extends StatelessWidget {
  const AppTourCard({super.key, this.compact = false});

  /// Desktop uses tighter padding and no horizontal page gutter.
  final bool compact;

  static const String replayLocation = '/onboarding?replay=1';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final card = Material(
      color: AxisColors.surfaceLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: const ValueKey('app_tour_replay_card'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(replayLocation),
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: EdgeInsets.all(compact ? 14 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AxisColors.borderSubtle, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AxisColors.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AxisColors.secondary.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.tour_rounded,
                    size: 19, color: AxisColors.secondarySoft),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTourTitle,
                      style: AxisFonts.getFont(
                        'Geist',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AxisColors.textHigh,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.appTourSubtitle,
                      style: AxisFonts.getFont(
                        'Geist',
                        fontSize: 12,
                        color: AxisColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // chevron_right carries matchTextDirection, so it mirrors in RTL by itself.
              const Icon(Icons.chevron_right_rounded,
                  size: 22, color: AxisColors.textDim),
            ],
          ),
        ),
      ),
    );
    if (compact) return card;
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: card);
  }
}
