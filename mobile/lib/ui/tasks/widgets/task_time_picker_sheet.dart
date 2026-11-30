import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/widgets.dart';
import 'package:axis/domain/calendar_scheduler.dart';
import 'package:axis/ui/tasks/widgets/task_time_picker_controls.dart';

/// Robust AXIS Due Time picker modal with precision hour/minute steppers,
/// AM/PM toggle, quarter-hour snaps, +/-15m nudges, and curated time-of-day slots.
class TaskTimePickerSheet extends StatefulWidget {
  const TaskTimePickerSheet({
    super.key,
    required this.initialTime,
    required this.onApplied,
    required this.onCleared,
    this.isDesktop = false,
  });

  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay> onApplied;
  final VoidCallback onCleared;
  final bool isDesktop;

  static Future<void> show({
    required BuildContext context,
    required TimeOfDay initialTime,
    required ValueChanged<TimeOfDay> onApplied,
    required VoidCallback onCleared,
    bool isDesktop = false,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (isDesktop) {
      return showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.65),
        builder: (dialogCtx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: TaskTimePickerSheet(
              initialTime: initialTime,
              isDesktop: true,
              onApplied: (time) {
                onApplied(time);
                Navigator.of(dialogCtx).pop();
              },
              onCleared: () {
                onCleared();
                Navigator.of(dialogCtx).pop();
              },
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => ModalSheetScaffold(
        child: TaskTimePickerSheet(
          initialTime: initialTime,
          isDesktop: false,
          onApplied: (time) {
            onApplied(time);
            Navigator.of(sheetCtx).pop();
          },
          onCleared: () {
            onCleared();
            Navigator.of(sheetCtx).pop();
          },
        ),
      ),
    );
  }

  @override
  State<TaskTimePickerSheet> createState() => _TaskTimePickerSheetState();
}

class _TaskTimePickerSheetState extends State<TaskTimePickerSheet> {
  late int _totalMinutes;

  @override
  void initState() {
    super.initState();
    _totalMinutes =
        (widget.initialTime.hour * 60 + widget.initialTime.minute) % (24 * 60);
  }

  TimeOfDay get _currentTime =>
      TimeOfDay(hour: _totalMinutes ~/ 60, minute: _totalMinutes % 60);
  int get _hour24 => _totalMinutes ~/ 60;
  int get _minute => _totalMinutes % 60;
  bool get _isPm => _hour24 >= 12;
  int get _hour12 => (_hour24 % 12) == 0 ? 12 : (_hour24 % 12);

  void _setMinutes(int nextTotalMinutes) {
    setState(() {
      _totalMinutes = ((nextTotalMinutes % (24 * 60)) + (24 * 60)) % (24 * 60);
    });
  }

  void _setPeriod(bool pm) {
    if (pm == _isPm) return;
    _setMinutes(_totalMinutes + (pm ? 12 * 60 : -12 * 60));
  }

  String _formatTime(BuildContext context, TimeOfDay t) =>
      MaterialLocalizations.of(context).formatTimeOfDay(t);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final nextSlotMin = CalendarScheduler.defaultTodayTaskStartMinute(DateTime.now());
    final nextSlotTime =
        TimeOfDay(hour: nextSlotMin ~/ 60, minute: nextSlotMin % 60);

    final presets = <({String key, String label, TimeOfDay time, IconData icon})>[
      (
        key: 'next_slot',
        label: isArabic ? 'أقرب وقت' : 'Next Slot',
        time: nextSlotTime,
        icon: Icons.bolt_rounded,
      ),
      (
        key: 'morning',
        label: isArabic ? 'صباحاً' : 'Morning',
        time: const TimeOfDay(hour: 9, minute: 0),
        icon: Icons.wb_sunny_outlined,
      ),
      (
        key: 'midday',
        label: isArabic ? 'ظهراً' : 'Midday',
        time: const TimeOfDay(hour: 12, minute: 0),
        icon: Icons.light_mode_outlined,
      ),
      (
        key: 'afternoon',
        label: isArabic ? 'بعد الظهر' : 'Afternoon',
        time: const TimeOfDay(hour: 15, minute: 0),
        icon: Icons.wb_twilight_rounded,
      ),
      (
        key: 'evening',
        label: isArabic ? 'مساءً' : 'Evening',
        time: const TimeOfDay(hour: 18, minute: 0),
        icon: Icons.nights_stay_outlined,
      ),
      (
        key: 'night',
        label: isArabic ? 'ليلاً' : 'Night',
        time: const TimeOfDay(hour: 21, minute: 0),
        icon: Icons.bedtime_outlined,
      ),
    ];

    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        widget.isDesktop ? 18 : 12,
        20,
        (widget.isDesktop ? 20 : 24) + keyboardInset,
      ),
      decoration: BoxDecoration(
        color: const Color(0xF50D1524),
        borderRadius: widget.isDesktop
            ? BorderRadius.circular(16)
            : const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AxisColors.borderPrimary, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 28,
            spreadRadius: 4,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.isDesktop) ...[
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AxisColors.borderGlass2,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AxisColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: AxisColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isArabic ? 'تعيين وقت الاستحقاق' : 'SET DUE TIME',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AxisColors.textHigh,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.3,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: isArabic ? 'إغلاق' : 'Close',
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AxisColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TaskTimeDigitalDial(
              hour12: _hour12,
              minute: _minute,
              isPm: _isPm,
              isArabic: isArabic,
              onHourDelta: (d) => _setMinutes(_totalMinutes + d * 60),
              onMinuteDelta: (d) => _setMinutes(_totalMinutes + d),
              onPeriodChanged: _setPeriod,
            ),
            const SizedBox(height: 10),
            TaskTimeQuarterNudgeBar(
              currentMinute: _minute,
              isArabic: isArabic,
              onNudgeMinutes: (d) => _setMinutes(_totalMinutes + d),
              onSelectMinute: (m) => _setMinutes(_hour24 * 60 + m),
            ),
            const SizedBox(height: 16),
            Text(
              isArabic ? 'أوقات سريعة' : 'QUICK TIME SLOTS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AxisColors.textMuted,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 8.0;
                final cols = constraints.maxWidth < 300 ? 2 : 3;
                final itemWidth =
                    (constraints.maxWidth - spacing * (cols - 1)) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final p in presets)
                      SizedBox(
                        width: itemWidth,
                        child: TaskTimeSlotTile(
                          key: ValueKey('due_time_preset_${p.key}'),
                          icon: p.icon,
                          label: p.label,
                          timeLabel: _formatTime(context, p.time),
                          isSelected: _hour24 == p.time.hour &&
                              _minute == p.time.minute,
                          onTap: () =>
                              _setMinutes(p.time.hour * 60 + p.time.minute),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    key: const ValueKey('due_time_auto_button'),
                    onPressed: widget.onCleared,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: AxisColors.textMuted,
                      side: const BorderSide(color: AxisColors.borderSubtle),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(isArabic ? 'تلقائي' : 'Auto'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 4,
                  child: FilledButton(
                    key: const ValueKey('due_time_apply_button'),
                    onPressed: () => widget.onApplied(_currentTime),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      backgroundColor: AxisColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isArabic
                          ? 'تعيين (${_formatTime(context, _currentTime)})'
                          : 'Set ${_formatTime(context, _currentTime)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
