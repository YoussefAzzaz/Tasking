import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Compact numeric keypad and calm completion panel used by [FajrAlarmDialog].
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
                  color: AxisColors.warning,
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

class FajrSuccessPanel extends StatelessWidget {
  const FajrSuccessPanel({
    super.key,
    required this.isArabic,
  });

  final bool isArabic;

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
      child: Text(
        isArabic
            ? 'صباح الخير! تم إيقاف منبه الفجر.'
            : 'Good morning! Fajr alarm stopped.',
        textAlign: TextAlign.center,
        style: AxisFonts.getFont(
          'Geist',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AxisColors.success,
        ),
      ),
    );
  }
}
