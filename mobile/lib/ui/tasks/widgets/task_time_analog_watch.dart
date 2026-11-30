import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Active selection mode for the circular analog watch dial.
enum TaskWatchSelectionMode { hour, minute }

/// Classic Material-style circular analog watch face with tappable HH:MM readout
/// and AM/PM toggle, styled natively in AXIS Obsidian tokens.
///
/// Selecting an hour on the dial automatically transitions to minute selection
/// for fast, familiar 2-tap/drag time picking on both mobile and desktop.
class TaskTimeAnalogWatch extends StatefulWidget {
  const TaskTimeAnalogWatch({
    super.key,
    required this.hour12,
    required this.minute,
    required this.isPm,
    required this.isArabic,
    required this.onHourSelected,
    required this.onMinuteSelected,
    required this.onPeriodChanged,
  });

  final int hour12;
  final int minute;
  final bool isPm;
  final bool isArabic;
  final ValueChanged<int> onHourSelected;
  final ValueChanged<int> onMinuteSelected;
  final ValueChanged<bool> onPeriodChanged;

  @override
  State<TaskTimeAnalogWatch> createState() => _TaskTimeAnalogWatchState();
}

class _TaskTimeAnalogWatchState extends State<TaskTimeAnalogWatch> {
  TaskWatchSelectionMode _mode = TaskWatchSelectionMode.hour;

  void _updateFromLocalPosition(Offset localPos, double diameter) {
    final center = Offset(diameter / 2, diameter / 2);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    // Ignore tiny taps dead-center on the pivot so angle doesn't jitter randomly.
    if (dx * dx + dy * dy < 64) return;

    // 12 o'clock = 0 rad, increasing clockwise in [0, 2*pi).
    final rawAngle = math.atan2(dy, dx) + (math.pi / 2);
    final angle = rawAngle < 0 ? rawAngle + (2 * math.pi) : rawAngle;

    if (_mode == TaskWatchSelectionMode.hour) {
      final step = ((angle / (2 * math.pi)) * 12).round() % 12;
      final nextHour12 = step == 0 ? 12 : step;
      if (nextHour12 != widget.hour12) {
        HapticFeedback.selectionClick();
        widget.onHourSelected(nextHour12);
      }
    } else {
      final nextMinute = ((angle / (2 * math.pi)) * 60).round() % 60;
      if (nextMinute != widget.minute) {
        HapticFeedback.selectionClick();
        widget.onMinuteSelected(nextMinute);
      }
    }
  }

  void _finishDialInteraction() {
    if (_mode == TaskWatchSelectionMode.hour) {
      setState(() => _mode = TaskWatchSelectionMode.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hourStr = widget.hour12.toString().padLeft(2, '0');
    final minStr = widget.minute.toString().padLeft(2, '0');

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ReadoutSegment(
                key: const ValueKey('due_time_hour_mode'),
                text: hourStr,
                selected: _mode == TaskWatchSelectionMode.hour,
                tooltip: widget.isArabic ? 'اختيار الساعة' : 'Select hour',
                onTap: () => setState(() => _mode = TaskWatchSelectionMode.hour),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  ':',
                  style: AxisFonts.jetBrainsMono(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AxisColors.textMuted,
                  ),
                ),
              ),
              _ReadoutSegment(
                key: const ValueKey('due_time_minute_mode'),
                text: minStr,
                selected: _mode == TaskWatchSelectionMode.minute,
                tooltip: widget.isArabic ? 'اختيار الدقائق' : 'Select minutes',
                onTap: () => setState(() => _mode = TaskWatchSelectionMode.minute),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _WatchPeriodButton(
                    key: const ValueKey('due_time_am_button'),
                    label: widget.isArabic ? 'ص' : 'AM',
                    selected: !widget.isPm,
                    onTap: () => widget.onPeriodChanged(false),
                  ),
                  const SizedBox(height: 6),
                  _WatchPeriodButton(
                    key: const ValueKey('due_time_pm_button'),
                    label: widget.isArabic ? 'م' : 'PM',
                    selected: widget.isPm,
                    onTap: () => widget.onPeriodChanged(true),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final diameter = math.min(constraints.maxWidth, 224.0);
              return Center(
                child: SizedBox(
                  width: diameter,
                  height: diameter,
                  child: GestureDetector(
                    key: const ValueKey('due_time_analog_watch'),
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) =>
                        _updateFromLocalPosition(d.localPosition, diameter),
                    onTapUp: (_) => _finishDialInteraction(),
                    onPanStart: (d) =>
                        _updateFromLocalPosition(d.localPosition, diameter),
                    onPanUpdate: (d) =>
                        _updateFromLocalPosition(d.localPosition, diameter),
                    onPanEnd: (_) => _finishDialInteraction(),
                    child: CustomPaint(
                      painter: _AnalogWatchPainter(
                        mode: _mode,
                        hour12: widget.hour12,
                        minute: widget.minute,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReadoutSegment extends StatelessWidget {
  const _ReadoutSegment({
    super.key,
    required this.text,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 72,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AxisColors.primary.withValues(alpha: 0.24)
                : AxisColors.surfaceHigh.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AxisColors.primary : AxisColors.borderSubtle,
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: Text(
            text,
            style: AxisFonts.jetBrainsMono(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: selected ? AxisColors.primarySoft : AxisColors.textHigh,
            ),
          ),
        ),
      ),
    );
  }
}

class _WatchPeriodButton extends StatelessWidget {
  const _WatchPeriodButton({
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 48,
        height: 27,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AxisColors.primary.withValues(alpha: 0.25)
              : AxisColors.surfaceHigh.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AxisColors.primary : AxisColors.borderSubtle,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? AxisColors.primarySoft : AxisColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _AnalogWatchPainter extends CustomPainter {
  const _AnalogWatchPainter({
    required this.mode,
    required this.hour12,
    required this.minute,
  });

  final TaskWatchSelectionMode mode;
  final int hour12;
  final int minute;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final labelRadius = radius - 26;

    // Watch dial background & rim
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()..color = AxisColors.surfaceLow,
    );
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = AxisColors.primary.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Selected angle (12 o'clock = -pi/2)
    final fraction = mode == TaskWatchSelectionMode.hour
        ? (hour12 % 12) / 12.0
        : minute / 60.0;
    final theta = (fraction * 2 * math.pi) - (math.pi / 2);
    final handEnd = Offset(
      center.dx + labelRadius * math.cos(theta),
      center.dy + labelRadius * math.sin(theta),
    );

    // Hand line
    canvas.drawLine(
      center,
      handEnd,
      Paint()
        ..color = AxisColors.primary
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Selected handle circle
    const handleRadius = 19.0;
    canvas.drawCircle(
      handEnd,
      handleRadius,
      Paint()..color = AxisColors.primary,
    );

    // When picking a non-5-minute value, draw a crisp center dot inside the selector
    final isExactLabel = mode == TaskWatchSelectionMode.hour || (minute % 5 == 0);
    if (!isExactLabel) {
      canvas.drawCircle(
        handEnd,
        3.5,
        Paint()..color = Colors.white,
      );
    }

    // Center pivot dot
    canvas.drawCircle(
      center,
      4.5,
      Paint()..color = AxisColors.primarySoft,
    );

    // 12 clock labels around the perimeter
    for (int i = 0; i < 12; i++) {
      final labelAngle = (i / 12.0) * 2 * math.pi - (math.pi / 2);
      final pos = Offset(
        center.dx + labelRadius * math.cos(labelAngle),
        center.dy + labelRadius * math.sin(labelAngle),
      );

      final String label;
      final bool isSelected;
      if (mode == TaskWatchSelectionMode.hour) {
        final h = i == 0 ? 12 : i;
        label = '$h';
        isSelected = h == hour12;
      } else {
        final m = i * 5;
        label = m.toString().padLeft(2, '0');
        isSelected = m == minute;
      }

      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: AxisFonts.jetBrainsMono(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AxisColors.textHigh,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      painter.paint(
        canvas,
        Offset(pos.dx - painter.width / 2, pos.dy - painter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AnalogWatchPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.hour12 != hour12 ||
      oldDelegate.minute != minute;
}
