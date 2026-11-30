import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/domain/recurrence_engine.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';
import 'package:axis/ui/tasks/widgets/task_recurrence_chips.dart';

/// Supported repeat schedule modes in the task creation/editing form.
enum TaskRepeatMode { once, daily, weekly }

/// Form component for configuring one-time, daily, or weekly repeating tasks
/// with interactive day-of-week selection and optional start/end period dates.
class TaskRecurrenceSelector extends StatelessWidget {
  const TaskRecurrenceSelector({
    super.key,
    required this.repeatMode,
    required this.selectedWeekdays,
    required this.onRepeatModeChanged,
    required this.onToggleWeekday,
    this.startDate,
    this.endDate,
    this.onPickStartDate,
    this.onPickEndDate,
    this.onClearEndDate,
    this.otherRecurrenceRule,
    this.onClearOtherRecurrence,
    this.selectedTime,
    this.estimateMin,
    this.showHeader = true,
  });

  final TaskRepeatMode repeatMode;
  final Set<int> selectedWeekdays;
  final ValueChanged<TaskRepeatMode> onRepeatModeChanged;
  final ValueChanged<int> onToggleWeekday;
  final DateTime? startDate;
  final DateTime? endDate;
  final VoidCallback? onPickStartDate;
  final VoidCallback? onPickEndDate;
  final VoidCallback? onClearEndDate;
  final String? otherRecurrenceRule;
  final VoidCallback? onClearOtherRecurrence;
  final TimeOfDay? selectedTime;
  final int? estimateMin;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    final isRepeating = repeatMode != TaskRepeatMode.once;
    final hasOtherRule = !isRepeating &&
        otherRecurrenceRule != null &&
        otherRecurrenceRule!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader)
          FieldLabel(
            label: isAr ? 'جدول التكرار' : 'REPEAT SCHEDULE',
          ),
        Row(
          children: [
            Expanded(
              child: RecurrenceScheduleModeChip(
                key: const ValueKey('recurrence_mode_once'),
                icon: Icons.event_available_rounded,
                label: isAr ? 'مرة واحدة' : 'One-time',
                isSelected: repeatMode == TaskRepeatMode.once && !hasOtherRule,
                accentColor: AxisColors.secondary,
                onTap: () {
                  if (hasOtherRule) onClearOtherRecurrence?.call();
                  if (repeatMode != TaskRepeatMode.once) {
                    onRepeatModeChanged(TaskRepeatMode.once);
                  }
                },
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: RecurrenceScheduleModeChip(
                key: const ValueKey('recurrence_mode_daily'),
                icon: Icons.today_rounded,
                label: isAr ? 'يومياً' : 'Daily',
                isSelected: repeatMode == TaskRepeatMode.daily,
                accentColor: AxisColors.tertiary,
                onTap: () {
                  if (repeatMode != TaskRepeatMode.daily) {
                    onRepeatModeChanged(TaskRepeatMode.daily);
                  }
                },
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: RecurrenceScheduleModeChip(
                key: const ValueKey('recurrence_mode_weekly'),
                icon: Icons.event_repeat_rounded,
                label: isAr ? 'أسبوعياً' : 'Weekly',
                isSelected: repeatMode == TaskRepeatMode.weekly,
                accentColor: AxisColors.primary,
                onTap: () {
                  if (repeatMode != TaskRepeatMode.weekly) {
                    onRepeatModeChanged(TaskRepeatMode.weekly);
                  }
                },
              ),
            ),
          ],
        ),
        if (hasOtherRule) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AxisColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AxisColors.success.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.repeat_rounded,
                    size: 14, color: AxisColors.success),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    RecurrenceEngine.formatHumanReadable(
                      otherRecurrenceRule,
                      isArabic: isAr,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AxisColors.textHigh,
                    ),
                  ),
                ),
                if (onClearOtherRecurrence != null) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: onClearOtherRecurrence,
                    child: const Icon(Icons.clear_rounded,
                        size: 14, color: AxisColors.textDim),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (repeatMode == TaskRepeatMode.weekly) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final weekday in RecurrenceEngine.orderedWeekdays)
                RecurrenceWeekdayPill(
                  key: ValueKey('weekly_day_$weekday'),
                  label: RecurrenceEngine.weekdayShortLabel(
                    weekday,
                    isArabic: isAr,
                  ),
                  isSelected: selectedWeekdays.contains(weekday),
                  onTap: () => onToggleWeekday(weekday),
                ),
            ],
          ),
        ],
        if (isRepeating) ...[
          const SizedBox(height: 10),
          _buildPeriodRangeRow(context, isAr),
          const SizedBox(height: 8),
          _buildSummaryBanner(context, isAr),
        ],
      ],
    );
  }

  Widget _buildPeriodRangeRow(BuildContext context, bool isAr) {
    final accent = repeatMode == TaskRepeatMode.daily
        ? AxisColors.tertiary
        : AxisColors.primary;
    return Row(
      children: [
        Expanded(
          child: RecurrencePeriodDateBox(
            key: const ValueKey('recurrence_start_date_button'),
            label: isAr ? 'تاريخ البداية' : 'START DATE',
            valueText: startDate != null
                ? context.formatDate(startDate!, 'd MMM yyyy')
                : (isAr ? 'اليوم' : 'Today'),
            isSet: startDate != null,
            accentColor: accent,
            onTap: onPickStartDate,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RecurrencePeriodDateBox(
            key: const ValueKey('recurrence_end_date_button'),
            label: isAr ? 'تاريخ النهاية' : 'END DATE',
            valueText: endDate != null
                ? context.formatDate(endDate!, 'd MMM yyyy')
                : (isAr ? 'دائم (بلا نهاية)' : 'Forever'),
            isSet: endDate != null,
            accentColor: accent,
            onTap: onPickEndDate,
            onClear: endDate != null ? onClearEndDate : null,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryBanner(BuildContext context, bool isAr) {
    final accent = repeatMode == TaskRepeatMode.daily
        ? AxisColors.tertiary
        : AxisColors.primary;
    final textColor = repeatMode == TaskRepeatMode.daily
        ? AxisColors.tertiary
        : AxisColors.primarySoft;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.repeat_rounded, size: 14, color: textColor),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _buildSummaryText(context, isAr),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildSummaryText(BuildContext context, bool isAr) {
    final timePart = selectedTime != null
        ? (isAr
            ? ' الساعة ${selectedTime!.format(context)}'
            : ' at ${selectedTime!.format(context)}')
        : '';
    final durPart = (estimateMin != null && estimateMin! > 0)
        ? (isAr ? ' • $estimateMin د' : ' • ${estimateMin}m')
        : '';
    final untilPart = endDate != null
        ? (isAr
            ? ' · حتى ${context.formatDate(endDate!, 'd MMM yyyy')}'
            : ' · Until ${context.formatDate(endDate!, 'd MMM yyyy')}')
        : '';

    if (repeatMode == TaskRepeatMode.daily) {
      return isAr
          ? 'يتكرر يومياً$timePart$durPart$untilPart'
          : 'Repeats daily$timePart$durPart$untilPart';
    }

    final sortedDays = selectedWeekdays.toList()..sort();
    final daysStr = sortedDays.isEmpty
        ? (isAr ? 'اختر يوماً' : 'Select a day')
        : sortedDays
            .map((d) => RecurrenceEngine.weekdayFullLabel(d, isArabic: isAr))
            .join(isAr ? '، ' : ', ');
    return isAr
        ? 'يتكرر كل $daysStr$timePart$durPart$untilPart'
        : 'Repeats every $daysStr$timePart$durPart$untilPart';
  }
}
