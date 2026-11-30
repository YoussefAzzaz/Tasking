import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/domain/fajr_challenge_engine.dart';

/// Displays the current Fajr arithmetic round header, countdown timer bar,
/// math expression, and entered-digits preview box.
class FajrMathPromptCard extends StatelessWidget {
  const FajrMathPromptCard({
    super.key,
    required this.isArabic,
    required this.roundIndex,
    required this.secondsLeft,
    required this.timeLimitSeconds,
    required this.expression,
    required this.userAnswer,
    required this.hasError,
  });

  final bool isArabic;
  final int roundIndex;
  final int secondsLeft;
  final int timeLimitSeconds;
  final String expression;
  final String userAnswer;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final timerRatio = (secondsLeft / timeLimitSeconds).clamp(0.0, 1.0);
    final urgent = secondsLeft <= 7;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isArabic
                  ? 'المرحلة ${roundIndex + 1} من ${FajrChallengeEngine.totalMathRounds}'
                  : 'ROUND ${roundIndex + 1} OF ${FajrChallengeEngine.totalMathRounds}',
              style: AxisFonts.jetBrainsMono(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AxisColors.secondary,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_rounded,
                  size: 14,
                  color: urgent ? AxisColors.danger : AxisColors.warning,
                ),
                const SizedBox(width: 4),
                Text(
                  '${secondsLeft}s',
                  key: const ValueKey('fajr_round_timer'),
                  style: AxisFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: urgent ? AxisColors.danger : AxisColors.warning,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: timerRatio,
            minHeight: 4,
            backgroundColor: AxisColors.surfaceHigh,
            valueColor: AlwaysStoppedAnimation<Color>(
              urgent ? AxisColors.danger : AxisColors.secondary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: AxisColors.surfaceLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AxisColors.borderPrimary, width: 1.5),
          ),
          child: Column(
            children: [
              Text(
                expression,
                key: const ValueKey('fajr_math_expression'),
                textDirection: TextDirection.ltr,
                style: AxisFonts.jetBrainsMono(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AxisColors.textHigh,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 36,
                width: 144,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AxisColors.surfaceLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasError
                        ? AxisColors.danger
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
        ),
      ],
    );
  }
}
