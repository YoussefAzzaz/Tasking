import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/domain/onboarding_flow.dart';

/// Row of progress dots; the current page is an elongated pill in the accent color.
class OnboardingProgressDots extends StatelessWidget {
  const OnboardingProgressDots({
    super.key,
    required this.progress,
    required this.accent,
  });

  final OnboardingProgress progress;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < OnboardingProgress.total; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == progress.index ? 22 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == progress.index
                    ? accent
                    : (i < progress.index
                        ? accent.withValues(alpha: 0.45)
                        : AxisColors.surfaceHighest),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
        ],
      ),
    );
  }
}

/// Top bar: localized step counter on one side, skip (or close) on the other.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.progress,
    required this.replay,
    required this.onSkip,
  });

  final OnboardingProgress progress;
  final bool replay;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.onboardingStepCounter(
                    progress.index + 1, OnboardingProgress.total),
                style: AxisFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: l10n.isArabic ? 0 : 1.0,
                  color: AxisColors.textDim,
                ),
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('onboarding_skip_button'),
            onPressed: onSkip,
            style: TextButton.styleFrom(
              minimumSize: const Size(64, 48),
              foregroundColor: AxisColors.textMuted,
            ),
            child: Text(
              replay ? l10n.onboardingClose : l10n.onboardingSkip,
              style: AxisFonts.getFont(
                'Geist',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom bar: progress dots above Back and Next / Start buttons.
class OnboardingBottomBar extends StatelessWidget {
  const OnboardingBottomBar({
    super.key,
    required this.progress,
    required this.accent,
    required this.onBack,
    required this.onNext,
  });

  final OnboardingProgress progress;
  final Color accent;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OnboardingProgressDots(progress: progress, accent: accent),
          const SizedBox(height: 14),
          Row(
            children: [
              if (!progress.isFirst) ...[
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    key: const ValueKey('onboarding_back_button'),
                    onPressed: onBack,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AxisColors.textHigh,
                      minimumSize: const Size(88, 48),
                      side: const BorderSide(
                          color: AxisColors.borderGlass2, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(l10n.onboardingBack),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    key: const ValueKey('onboarding_next_button'),
                    onPressed: onNext,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AxisColors.primary,
                      foregroundColor: AxisColors.textHigh,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: AxisFonts.getFont(
                        'Geist',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(
                      progress.isLast ? l10n.onboardingStart : l10n.onboardingNext,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
