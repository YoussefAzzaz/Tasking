import 'package:flutter/material.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/ui/tasks/widgets/share_task_sheet.dart';
import '../../../../core/theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../data/habit_repository.dart';
import '../../../common/axis_snackbar.dart';

/// Overflow options menu (Share, Edit, Delete) for a desktop habit row.
class DesktopHabitOptionsMenu extends StatelessWidget {
  const DesktopHabitOptionsMenu({
    super.key,
    required this.habit,
    required this.onEditHabit,
    required this.onDeleteHabit,
  });

  final Habit habit;
  final VoidCallback onEditHabit;
  final Future<void> Function(Habit habit) onDeleteHabit;

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context).isArabic;

    return PopupMenuButton<String>(
      key: ValueKey('desktop_habit_more_${habit.id}'),
      icon: const Icon(
        Icons.more_vert_rounded,
        size: 18,
        color: AxisColors.textDim,
      ),
      tooltip: isArabic ? 'خيارات العادة' : 'Habit options',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      color: AxisColors.surfaceHigh,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AxisColors.borderPrimary, width: 1.0),
      ),
      onSelected: (action) async {
        if (action == 'share') {
          await ShareTaskSheet.showForHabit(context, habit);
        } else if (action == 'edit') {
          onEditHabit();
        } else if (action == 'delete') {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AxisColors.canvasBase,
              title: Text(
                isArabic ? 'حذف العادة' : 'Delete Habit',
                style: AxisFonts.spaceGrotesk(color: AxisColors.textHigh),
              ),
              content: Text(
                isArabic
                    ? 'هل أنت متأكد من حذف "${habit.name}"؟'
                    : 'Are you sure you want to delete "${habit.name}"?',
                style: AxisFonts.getFont('Geist', color: AxisColors.textMuted),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(
                    isArabic ? 'إلغاء' : 'Cancel',
                    style: AxisFonts.getFont('Geist', color: AxisColors.textMuted),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(
                    isArabic ? 'حذف' : 'Delete',
                    style: const TextStyle(color: AxisColors.priorityHigh),
                  ),
                ),
              ],
            ),
          );
          if (confirm == true) {
            final hName = habit.name;
            await onDeleteHabit(habit);
            if (context.mounted) {
              AxisSnackBar.showDeleted(context, itemTitle: hName, itemType: 'Habit');
            }
          }
        }
      },
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          value: 'share',
          height: 36,
          child: Row(
            children: [
              const Icon(Icons.ios_share_rounded,
                  size: 15, color: AxisColors.secondary),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'مشاركة العادة' : 'Share Habit',
                style: AxisFonts.getFont(
                  'Geist',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AxisColors.textHigh,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'edit',
          height: 36,
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, size: 15, color: AxisColors.primary),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'تعديل العادة' : 'Edit Habit',
                style: AxisFonts.getFont(
                  'Geist',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AxisColors.textHigh,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          height: 36,
          child: Row(
            children: [
              const Icon(Icons.delete_outline_rounded,
                  size: 15, color: AxisColors.priorityHigh),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'حذف العادة' : 'Delete Habit',
                style: AxisFonts.getFont(
                  'Geist',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AxisColors.priorityHigh,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
