import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Curated time-of-day quick preset tile used by [TaskTimePickerSheet].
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
