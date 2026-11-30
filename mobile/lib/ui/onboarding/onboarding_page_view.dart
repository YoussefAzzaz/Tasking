import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/domain/onboarding_flow.dart';
import 'package:axis/ui/onboarding/onboarding_step_style.dart';
import 'package:axis/ui/onboarding/widgets/onboarding_step_extras.dart';

/// One tour page. Narrow screens stack hero, headline and points in a single
/// scroll; wide (desktop) screens split the headline and the points side by side.
class OnboardingPageView extends StatelessWidget {
  const OnboardingPageView({
    super.key,
    required this.step,
    required this.copy,
    required this.wide,
  });

  final OnboardingStep step;
  final OnboardingCopy copy;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final style = onboardingStyleFor(step);
    final isAr = context.isArabic;

    final header = _Header(copy: copy, style: style, isAr: isAr, centered: wide);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingStepExtras(step: step, accent: style.accent),
        for (var i = 0; i < copy.points.length; i++) ...[
          OnboardingPointTile(
            icon: style.pointIcons[i],
            accent: style.accent,
            point: copy.points[i],
          ),
          if (i != copy.points.length - 1) const SizedBox(height: 10),
        ],
      ],
    );

    if (wide) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 5, child: Center(child: SingleChildScrollView(child: header))),
            const SizedBox(width: 40),
            Expanded(
              flex: 6,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: body,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, const SizedBox(height: 20), body],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.copy,
    required this.style,
    required this.isAr,
    required this.centered,
  });

  final OnboardingCopy copy;
  final OnboardingStepStyle style;
  final bool isAr;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final align = centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: _HeroIcon(style: style, size: centered ? 96 : 64)),
        const SizedBox(height: 14),
        Text(
          copy.eyebrow,
          textAlign: textAlign,
          style: AxisFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: isAr ? 0 : 1.4,
            color: style.accent,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            copy.title,
            textAlign: textAlign,
            style: AxisFonts.spaceGrotesk(
              fontSize: centered ? 32 : 24,
              fontWeight: FontWeight.w700,
              height: 1.2,
              letterSpacing: isAr ? 0 : -0.5,
              color: AxisColors.textHigh,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          copy.summary,
          textAlign: textAlign,
          style: AxisFonts.getFont(
            'Geist',
            fontSize: 14.5,
            height: 1.45,
            color: AxisColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _HeroIcon extends StatelessWidget {
  const _HeroIcon({required this.style, required this.size});
  final OnboardingStepStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: style.accent.withValues(alpha: 0.12),
        border: Border.all(color: style.accent.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: style.accent.withValues(alpha: 0.28),
            blurRadius: 32,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Icon(style.icon, size: size * 0.46, color: style.accent),
    );
  }
}

/// A single feature explanation: accent icon tile, title and body.
class OnboardingPointTile extends StatelessWidget {
  const OnboardingPointTile({
    super.key,
    required this.icon,
    required this.accent,
    required this.point,
  });

  final IconData icon;
  final Color accent;
  final OnboardingPoint point;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AxisColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AxisColors.borderSubtle, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withValues(alpha: 0.32)),
            ),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  point.title,
                  style: AxisFonts.getFont(
                    'Geist',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AxisColors.textHigh,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  point.body,
                  style: AxisFonts.getFont(
                    'Geist',
                    fontSize: 13.5,
                    height: 1.45,
                    color: AxisColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
