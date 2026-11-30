import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Displays the gentle Fajr wake-up arithmetic prompt and entered-digits preview.
class FajrMathPromptCard extends StatelessWidget {
  const FajrMathPromptCard({
    super.key,
    required this.isArabic,
    required this.expression,
    required this.userAnswer,
    required this.hasError,
  });

  final bool isArabic;
  final String expression;
  final String userAnswer;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AxisColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError ? AxisColors.warning : AxisColors.borderPrimary,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            isArabic
                ? 'حل هذه المسألة السريعة لإيقاف المنبه'
                : 'Quick check to confirm you are awake',
            textAlign: TextAlign.center,
            style: AxisFonts.getFont(
              'Geist',
              fontSize: 12,
              color: AxisColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            expression,
            key: const ValueKey('fajr_math_expression'),
            textDirection: TextDirection.ltr,
            style: AxisFonts.jetBrainsMono(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AxisColors.textHigh,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 38,
            width: 152,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AxisColors.surfaceLowest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasError
                    ? AxisColors.warning
                    : AxisColors.secondary.withValues(alpha: 0.7),
              ),
            ),
            child: Text(
              userAnswer.isEmpty
                  ? (isArabic ? 'اكتب الإجابة' : 'Tap answer')
                  : userAnswer,
              textDirection: TextDirection.ltr,
              style: AxisFonts.jetBrainsMono(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: userAnswer.isEmpty
                    ? AxisColors.textDim
                    : AxisColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
