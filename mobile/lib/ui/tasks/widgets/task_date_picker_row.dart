import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';

/// Compact 2-column schedule section:
/// - Row 1: Due Date | Due Time
/// - Row 2: Task Duration | Repeat Schedule (with optional expandable repeat panel below)
class TaskDatePickerRow extends StatelessWidget {
  const TaskDatePickerRow({
    super.key,
    required this.selectedDate,
    required this.estimateMin,
    required this.onPickDate,
    required this.onClearDate,
    required this.onPickDuration,
    required this.onClearDuration,
    this.selectedTime,
    this.onPickTime,
    this.onClearTime,
    this.repeatSummaryLabel,
    this.isRepeatActive = false,
    this.isRepeatExpanded = false,
    this.onToggleRepeatExpanded,
    this.repeatPanel,
  });

  final DateTime? selectedDate;
  final int? estimateMin;
  final VoidCallback onPickDate;
  final VoidCallback onClearDate;
  final VoidCallback onPickDuration;
  final VoidCallback onClearDuration;
  final TimeOfDay? selectedTime;
  final VoidCallback? onPickTime;
  final VoidCallback? onClearTime;
  final String? repeatSummaryLabel;
  final bool isRepeatActive;
  final bool isRepeatExpanded;
  final VoidCallback? onToggleRepeatExpanded;
  final Widget? repeatPanel;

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
            Expanded(child: _buildDueDateField(context, isArabic)),
            const SizedBox(width: 8),
            Expanded(child: _buildDueTimeField(context, isArabic)),
          ],
        ),
        const SizedBox(height: 14),

        // Row 2: Task Duration + Repeat Schedule side-by-side compact buttons
        Row(
          children: [
            Expanded(
              child: FieldLabel(
                label: isArabic ? 'مدة المهمة' : 'TASK DURATION',
              ),
            ),
            if (onToggleRepeatExpanded != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: FieldLabel(
                  label: isArabic ? 'جدول التكرار' : 'REPEAT SCHEDULE',
                ),
              ),
            ],
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _buildDurationButton(
                context,
                isArabic: isArabic,
                activeMinutes: activeMinutes,
                isMicro: isMicro,
              ),
            ),
            if (onToggleRepeatExpanded != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _buildRepeatButton(context, isArabic: isArabic),
              ),
            ],
          ],
        ),
        if (isRepeatExpanded && repeatPanel != null) ...[
          const SizedBox(height: 10),
          repeatPanel!,
        ],
      ],
    );
  }

  Widget _buildDurationButton(
    BuildContext context, {
    required bool isArabic,
    required int activeMinutes,
    required bool isMicro,
  }) {
    final accent = isMicro ? AxisColors.secondary : AxisColors.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('task_duration_custom_button'),
        onTap: onPickDuration,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accent.withValues(alpha: 0.5),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isMicro ? Icons.bolt_rounded : Icons.timer_outlined,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isArabic ? '$activeMinutes دقيقة' : '$activeMinutes min',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AxisColors.textHigh,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isMicro
                      ? (isArabic ? 'مصغرة' : 'Micro')
                      : (isArabic ? 'تركيز' : 'Focus'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isMicro
                        ? AxisColors.secondarySoft
                        : AxisColors.primarySoft,
                  ),
                ),
              ),
              if (activeMinutes != 15) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClearDuration,
                  child: const Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: AxisColors.textDim,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRepeatButton(BuildContext context, {required bool isArabic}) {
    final label = repeatSummaryLabel ?? (isArabic ? 'مرة واحدة' : 'One-time');
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('task_repeat_schedule_button'),
        onTap: onToggleRepeatExpanded,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: isRepeatActive
                ? AxisColors.primary.withValues(alpha: 0.18)
                : AxisColors.surfaceHigh.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: (isRepeatActive || isRepeatExpanded)
                  ? AxisColors.primary
                  : AxisColors.borderSubtle,
              width: (isRepeatActive || isRepeatExpanded) ? 1.3 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isRepeatActive
                    ? Icons.event_repeat_rounded
                    : Icons.event_available_rounded,
                size: 16,
                color:
                    isRepeatActive ? AxisColors.primarySoft : AxisColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isRepeatActive
                        ? AxisColors.textHigh
                        : AxisColors.textMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                isRepeatExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AxisColors.textDim,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDueDateField(BuildContext context, bool isArabic) {
    return InkWell(
      key: const ValueKey('task_pick_date_button'),
      onTap: onPickDate,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              size: 17,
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
                  fontSize: 12.5,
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
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              size: 17,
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
                  fontSize: 12.5,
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
