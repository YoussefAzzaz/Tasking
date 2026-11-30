import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Precision digital hour/minute + AM/PM dial for [TaskTimePickerSheet].
class TaskTimeDigitalDial extends StatelessWidget {
  const TaskTimeDigitalDial({
    super.key,
    required this.hour12,
    required this.minute,
    required this.isPm,
    required this.isArabic,
    required this.onHourDelta,
    required this.onMinuteDelta,
    required this.onPeriodChanged,
  });

  final int hour12;
  final int minute;
  final bool isPm;
  final bool isArabic;
  final ValueChanged<int> onHourDelta;
  final ValueChanged<int> onMinuteDelta;
  final ValueChanged<bool> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final hourStr = hour12.toString().padLeft(2, '0');
    final minStr = minute.toString().padLeft(2, '0');

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AxisColors.surfaceLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AxisColors.primary.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StepperColumn(
              valueText: hourStr,
              upKey: const ValueKey('due_time_hour_up'),
              downKey: const ValueKey('due_time_hour_down'),
              upTooltip: isArabic ? 'زيادة ساعة' : 'Next hour',
              downTooltip: isArabic ? 'إنقاص ساعة' : 'Previous hour',
              onIncrement: () => onHourDelta(1),
              onDecrement: () => onHourDelta(-1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                ':',
                style: AxisFonts.jetBrainsMono(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AxisColors.primarySoft,
                ),
              ),
            ),
            _StepperColumn(
              valueText: minStr,
              upKey: const ValueKey('due_time_min_up'),
              downKey: const ValueKey('due_time_min_down'),
              upTooltip: isArabic ? 'زيادة 5 دقائق' : 'Add 5 minutes',
              downTooltip: isArabic ? 'إنقاص 5 دقائق' : 'Subtract 5 minutes',
              onIncrement: () => onMinuteDelta(5),
              onDecrement: () => onMinuteDelta(-5),
            ),
            const SizedBox(width: 14),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PeriodButton(
                  key: const ValueKey('due_time_am_button'),
                  label: isArabic ? 'ص' : 'AM',
                  selected: !isPm,
                  onTap: () => onPeriodChanged(false),
                ),
                const SizedBox(height: 6),
                _PeriodButton(
                  key: const ValueKey('due_time_pm_button'),
                  label: isArabic ? 'م' : 'PM',
                  selected: isPm,
                  onTap: () => onPeriodChanged(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick `-15m` / `+15m` nudge & `:00 / :15 / :30 / :45` quarter-hour strip.
class TaskTimeQuarterNudgeBar extends StatelessWidget {
  const TaskTimeQuarterNudgeBar({
    super.key,
    required this.currentMinute,
    required this.isArabic,
    required this.onNudgeMinutes,
    required this.onSelectMinute,
  });

  final int currentMinute;
  final bool isArabic;
  final ValueChanged<int> onNudgeMinutes;
  final ValueChanged<int> onSelectMinute;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final delta in [-15, 15]) ...[
          Expanded(
            child: InkWell(
              key: ValueKey('due_time_nudge_$delta'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => onNudgeMinutes(delta),
              child: Container(
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AxisColors.surfaceHigh.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AxisColors.borderSubtle),
                ),
                child: Text(
                  delta > 0
                      ? (isArabic ? '+$delta د' : '+${delta}m')
                      : (isArabic ? '$delta د' : '${delta}m'),
                  style: AxisFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AxisColors.textHigh,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        for (final q in [0, 15, 30, 45]) ...[
          Expanded(
            child: InkWell(
              key: ValueKey('due_time_quarter_$q'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => onSelectMinute(q),
              child: Container(
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: currentMinute == q
                      ? AxisColors.secondary.withValues(alpha: 0.22)
                      : AxisColors.surfaceLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: currentMinute == q
                        ? AxisColors.secondary
                        : AxisColors.borderSubtle,
                  ),
                ),
                child: Text(
                  ':${q.toString().padLeft(2, '0')}',
                  style: AxisFonts.jetBrainsMono(
                    fontSize: 11.5,
                    fontWeight:
                        currentMinute == q ? FontWeight.w700 : FontWeight.w500,
                    color: currentMinute == q
                        ? AxisColors.secondarySoft
                        : AxisColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
          if (q != 45) const SizedBox(width: 4),
        ],
      ],
    );
  }
}

/// Curated time-of-day quick preset tile.
class TaskTimeSlotTile extends StatelessWidget {
  const TaskTimeSlotTile({
    super.key,
    required this.icon,
    required this.label,
    required this.timeLabel,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String timeLabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AxisColors.primary.withValues(alpha: 0.2)
              : AxisColors.surfaceHigh.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AxisColors.primary : AxisColors.borderSubtle,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 14,
                  color:
                      isSelected ? AxisColors.primarySoft : AxisColors.textDim,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AxisColors.textHigh
                          : AxisColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              timeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AxisFonts.jetBrainsMono(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color:
                    isSelected ? AxisColors.primarySoft : AxisColors.textHigh,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperColumn extends StatelessWidget {
  const _StepperColumn({
    required this.valueText,
    required this.upKey,
    required this.downKey,
    required this.upTooltip,
    required this.downTooltip,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String valueText;
  final Key upKey;
  final Key downKey;
  final String upTooltip;
  final String downTooltip;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: upKey,
          tooltip: upTooltip,
          visualDensity: VisualDensity.compact,
          onPressed: onIncrement,
          icon: const Icon(
            Icons.keyboard_arrow_up_rounded,
            color: AxisColors.textMuted,
            size: 24,
          ),
        ),
        Container(
          width: 66,
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AxisColors.surfaceHigh.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AxisColors.borderSubtle),
          ),
          child: Text(
            valueText,
            style: AxisFonts.jetBrainsMono(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AxisColors.textHigh,
            ),
          ),
        ),
        IconButton(
          key: downKey,
          tooltip: downTooltip,
          visualDensity: VisualDensity.compact,
          onPressed: onDecrement,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AxisColors.textMuted,
            size: 24,
          ),
        ),
      ],
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 52,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AxisColors.primary.withValues(alpha: 0.25)
              : AxisColors.surfaceHigh.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AxisColors.primary : AxisColors.borderSubtle,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? AxisColors.primarySoft : AxisColors.textMuted,
          ),
        ),
      ),
    );
  }
}
