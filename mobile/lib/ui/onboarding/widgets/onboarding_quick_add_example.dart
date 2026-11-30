import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Shows the quick-add grammar by coloring each recognized token of the
/// example sentence. Always rendered left-to-right: the parser grammar is Latin.
class OnboardingQuickAddExample extends StatelessWidget {
  const OnboardingQuickAddExample({super.key});

  static const List<(String, Color?)> _segments = [
    ('Review specs ', null),
    ('tmr at 3pm', AxisColors.secondarySoft),
    (' ', null),
    ('p1', AxisColors.priorityHigh),
    (' ', null),
    ('#dev', AxisColors.tertiary),
    (' ', null),
    ('45m', AxisColors.warning),
    (' ', null),
    ('every weekday', AxisColors.primarySoft),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final base = AxisFonts.jetBrainsMono(
      fontSize: 13.5,
      height: 1.5,
      color: AxisColors.textHigh,
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AxisColors.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AxisColors.borderPrimary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onboardingQuickAddLabel,
            style: AxisFonts.jetBrainsMono(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: l10n.isArabic ? 0 : 1.0,
              color: AxisColors.textDim,
            ),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text.rich(
                TextSpan(
                  style: base,
                  children: [
                    for (final (text, color) in _segments)
                      TextSpan(
                        text: text,
                        style: color == null
                            ? null
                            : TextStyle(color: color, fontWeight: FontWeight.w700),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
