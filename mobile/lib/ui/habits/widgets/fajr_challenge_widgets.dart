import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/domain/fajr_challenge_engine.dart';

/// Stage progress pills, math numpad, physical hold-to-confirm bar, and
/// completion panel used by [FajrAlarmDialog].
class FajrStageProgressBar extends StatelessWidget {
  const FajrStageProgressBar({
    super.key,
    required this.activeStage,
    required this.isSuccess,
  });

  final int activeStage;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(FajrChallengeEngine.totalStages, (index) {
        final done = index < activeStage;
        final current = index == activeStage && !isSuccess;
        return Expanded(
          child: Container(
            height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: done
                  ? AxisColors.success
                  : current
                      ? AxisColors.danger
                      : AxisColors.surfaceHigh,
            ),
          ),
        );
      }),
    );
  }
}

class FajrMathNumpad extends StatelessWidget {
  const FajrMathNumpad({
    super.key,
    required this.isArabic,
    required this.disabled,
    required this.onDigit,
    required this.onClear,
    required this.onSubmit,
  });

  final bool isArabic;
  final bool disabled;
  final ValueChanged<String> onDigit;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 244,
      child: Column(
        children: [
          _buildRow(['1', '2', '3']),
          const SizedBox(height: 6),
          _buildRow(['4', '5', '6']),
          const SizedBox(height: 6),
          _buildRow(['7', '8', '9']),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildKey(
                  keyId: 'C',
                  label: 'C',
                  color: AxisColors.danger,
                  onTap: onClear,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKey(
                  keyId: '0',
                  label: '0',
                  onTap: () => onDigit('0'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildKey(
                  keyId: 'OK',
                  label: isArabic ? 'تأكيد' : 'OK',
                  color: AxisColors.success,
                  onTap: onSubmit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      children: digits.map((d) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildKey(
              keyId: d,
              label: d,
              onTap: () => onDigit(d),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKey({
    required String keyId,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final isCustomColor = color != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('numpad_$keyId'),
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isCustomColor
                ? color.withValues(alpha: 0.2)
                : AxisColors.surfaceHigh.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isCustomColor ? color : AxisColors.borderSubtle,
            ),
          ),
          child: Text(
            label,
            style: AxisFonts.jetBrainsMono(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isCustomColor ? color : AxisColors.textHigh,
            ),
          ),
        ),
      ),
    );
  }
}

class FajrAwakeHoldStage extends StatelessWidget {
  const FajrAwakeHoldStage({
    super.key,
    required this.isArabic,
    required this.holdDurationSeconds,
    required this.isHolding,
    required this.holdProgress,
    required this.onHoldStart,
    required this.onHoldCancel,
  });

  final bool isArabic;
  final int holdDurationSeconds;
  final bool isHolding;
  final double holdProgress;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isArabic
              ? 'المرحلة الأخيرة — اضغط مطولاً $holdDurationSeconds ثوانٍ لإثبات أنك مستيقظ'
              : 'FINAL STAGE — HOLD FOR ${holdDurationSeconds}s TO PROVE YOU ARE UP',
          textAlign: TextAlign.center,
          style: AxisFonts.getFont(
            'Geist',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AxisColors.warning,
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          key: const ValueKey('fajr_awake_hold_button'),
          onTapDown: (_) => onHoldStart(),
          onTapUp: (_) => onHoldCancel(),
          onTapCancel: onHoldCancel,
          child: Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              color: AxisColors.surfaceLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isHolding ? AxisColors.success : AxisColors.danger,
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                FractionallySizedBox(
                  widthFactor: holdProgress,
                  heightFactor: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AxisColors.success.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        size: 20,
                        color: isHolding ? AxisColors.success : AxisColors.textHigh,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isHolding
                            ? (isArabic
                                ? 'استمر بالضغط... ${(holdProgress * 100).round()}%'
                                : 'KEEP HOLDING... ${(holdProgress * 100).round()}%')
                            : (isArabic
                                ? 'اضغط مطولاً لإيقاف المنبه'
                                : 'HOLD TO STOP ALARM'),
                        style: AxisFonts.spaceGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AxisColors.textHigh,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class FajrSuccessPanel extends StatelessWidget {
  const FajrSuccessPanel({
    super.key,
    required this.isArabic,
    required this.showFollowupNotice,
  });

  final bool isArabic;
  final bool showFollowupNotice;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AxisColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AxisColors.borderEmerald),
      ),
      child: Column(
        children: [
          Text(
            isArabic
                ? 'تم التحقق بنجاح! تم إيقاف المنبه.'
                : 'Verification passed! Alarm stopping.',
            textAlign: TextAlign.center,
            style: AxisFonts.getFont(
              'Geist',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AxisColors.success,
            ),
          ),
          if (showFollowupNotice) ...[
            const SizedBox(height: 6),
            Text(
              isArabic
                  ? 'فحص الاستيقاظ سيتكرر بعد ٣ دقائق حتى تحدد صلاة الفجر كمكتملة.'
                  : 'Awake follow-up check set in 3 min until you mark Fajr prayed.',
              textAlign: TextAlign.center,
              style: AxisFonts.getFont(
                'Geist',
                fontSize: 11,
                color: AxisColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
