import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';

/// Form component for selecting task due date, due time, and task duration.
class TaskDatePickerRow extends StatelessWidget {
  const TaskDatePickerRow({
    super.key,
    required this.selectedDate,
    required this.estimateMin,
    required this.onPickDate,
    required this.onClearDate,
    required this.onPickDuration,
    required this.onClearDuration,
    required this.onSelectEstimateMin,
    this.selectedTime,
    this.onPickTime,
    this.onClearTime,
  });

  final DateTime? selectedDate;
  final int? estimateMin;
  final VoidCallback onPickDate;
  final VoidCallback onClearDate;
  final VoidCallback onPickDuration;
  final VoidCallback onClearDuration;
  final ValueChanged<int> onSelectEstimateMin;
  final TimeOfDay? selectedTime;
  final VoidCallback? onPickTime;
  final VoidCallback? onClearTime;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final activeMinutes = estimateMin ?? 15;
    final isMicro = activeMinutes <= 15;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row 1: Due Date + Due Time side-by-side
        Row(
          children: [
            Expanded(
              child: FieldLabel(
                label: isArabic ? 'تاريخ الاستحقاق' : 'DUE DATE',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FieldLabel(
                label: isArabic ? 'وقت الاستحقاق' : 'DUE TIME',
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _buildDueDateField(context, isArabic),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildDueTimeField(context, isArabic),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Row 2: Task Duration header + responsive preset selector
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      isArabic ? 'مدة المهمة' : 'TASK DURATION',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AxisColors.textMuted,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: (isMicro
                              ? AxisColors.secondary
                              : AxisColors.primary)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: (isMicro
                                ? AxisColors.secondary
                                : AxisColors.primary)
                            .withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isMicro) ...[
                          const Icon(
                            Icons.bolt_rounded,
                            size: 11,
                            color: AxisColors.secondary,
                          ),
                          const SizedBox(width: 2),
                        ],
                        Text(
                          isMicro
                              ? (isArabic ? 'مصغرة' : 'Micro')
                              : (isArabic ? 'تركيز' : 'Focus'),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: isMicro
                                ? AxisColors.secondarySoft
                                : AxisColors.primarySoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              key: const ValueKey('task_duration_custom_button'),
              onTap: onPickDuration,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AxisColors.surfaceHigh.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: (isMicro ? AxisColors.secondary : AxisColors.primary)
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isMicro ? Icons.bolt_rounded : Icons.timer_outlined,
                      size: 14,
                      color:
                          isMicro ? AxisColors.secondary : AxisColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isArabic ? '$activeMinutes دقيقة' : '$activeMinutes min',
                      style: const TextStyle(
                        color: AxisColors.textHigh,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.tune_rounded,
                      size: 13,
                      color: AxisColors.textMuted,
                    ),
                    if (activeMinutes != 15) ...[
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: onClearDuration,
                        child: const Icon(
                          Icons.close_rounded,
                          size: 14,
                          color: AxisColors.textDim,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final min in [5, 10, 15, 25, 30, 45, 60, 90, 120])
              InkWell(
                key: ValueKey('duration_preset_$min'),
                onTap: () => onSelectEstimateMin(min),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: activeMinutes == min
                        ? (min <= 15
                            ? AxisColors.secondary.withValues(alpha: 0.25)
                            : AxisColors.primary.withValues(alpha: 0.25))
                        : AxisColors.surfaceHigh.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: activeMinutes == min
                          ? (min <= 15
                              ? AxisColors.secondary
                              : AxisColors.primary)
                          : AxisColors.borderSubtle,
                      width: activeMinutes == min ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (min <= 15) ...[
                        const Icon(
                          Icons.bolt_rounded,
                          size: 12,
                          color: AxisColors.secondary,
                        ),
                        const SizedBox(width: 2),
                      ],
                      Text(
                        isArabic ? '$min د' : '${min}m',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: activeMinutes == min
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: activeMinutes == min
                              ? AxisColors.textHigh
                              : AxisColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDueDateField(BuildContext context, bool isArabic) {
    return InkWell(
      key: const ValueKey('task_pick_date_button'),
      onTap: onPickDate,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AxisColors.surfaceHigh.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selectedDate != null
                ? AxisColors.secondary
                : AxisColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month_rounded,
              size: 18,
              color: selectedDate != null
                  ? AxisColors.secondary
                  : AxisColors.textMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                selectedDate != null
                    ? context.formatDate(selectedDate!, 'EEE, d MMM yyyy')
                    : (isArabic ? 'تحديد تاريخ الاستحقاق' : 'Pick Due Date'),
                style: TextStyle(
                  color: selectedDate != null
                      ? AxisColors.textHigh
                      : AxisColors.textDim,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (selectedDate != null)
              GestureDetector(
                onTap: onClearDate,
                child: const Icon(
                  Icons.clear_rounded,
                  size: 16,
                  color: AxisColors.textDim,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDueTimeField(BuildContext context, bool isArabic) {
    final hasTime = selectedTime != null;
    return InkWell(
      key: const ValueKey('task_pick_time_button'),
      onTap: onPickTime,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AxisColors.surfaceHigh.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasTime ? AxisColors.primary : AxisColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 18,
              color: hasTime ? AxisColors.primary : AxisColors.textMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hasTime
                    ? selectedTime!.format(context)
                    : (isArabic ? 'تلقائي' : 'Auto'),
                style: TextStyle(
                  color: hasTime ? AxisColors.textHigh : AxisColors.textDim,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasTime && onClearTime != null)
              GestureDetector(
                onTap: onClearTime,
                child: const Icon(
                  Icons.clear_rounded,
                  size: 16,
                  color: AxisColors.textDim,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
