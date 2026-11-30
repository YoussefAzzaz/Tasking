import 'package:flutter/material.dart';
import 'package:axis/core/typography.dart';
import '../../../../core/theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../data/habit_category_repository.dart';
import '../../../../data/habit_repository.dart';
import '../../widgets/desktop_checkbox.dart';
import '../../widgets/telemetry_chip.dart';
import 'desktop_habit_options_menu.dart';

/// Responsive habit row for [DesktopDailyHabitsCard].
///
/// Adapts between a spacious single-line row on wide panels and a stacked
/// two-line card on narrow desktop widths so the habit name never gets cramped.
class DesktopHabitRow extends StatelessWidget {
  const DesktopHabitRow({
    super.key,
    required this.habit,
    required this.categories,
    required this.isEnabled,
    required this.isDone,
    required this.onToggleDone,
    required this.onToggleEnabled,
    required this.onEditHabit,
    required this.onDeleteHabit,
  });

  final Habit habit;
  final List<HabitCategory> categories;
  final bool isEnabled;
  final bool isDone;
  final ValueChanged<bool> onToggleDone;
  final ValueChanged<bool> onToggleEnabled;
  final VoidCallback onEditHabit;
  final Future<void> Function(Habit habit) onDeleteHabit;

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context).isArabic;
    final habitColor =
        HabitCategoryRepository().resolveHabitCategoryColor(habit, categories);

    final scheduleLabel = habit.scheduleType.isNotEmpty
        ? (isArabic
            ? (habit.scheduleType.toLowerCase() == 'daily'
                ? 'يومي'
                : habit.scheduleType)
            : habit.scheduleType)
        : (isArabic ? 'يومي' : 'Daily');
    final categoryLabel = habit.category.isNotEmpty
        ? (isArabic && habit.category.toLowerCase() == 'general'
            ? 'عام'
            : habit.category)
        : (isArabic ? 'عام' : 'General');
    final pausedLabel =
        !isEnabled ? (isArabic ? '  ·  (متوقفة)' : '  ·  (Paused)') : '';
    final senderHandle = (habit.senderUsername ?? '')
        .trim()
        .replaceFirst(RegExp(r'^@+'), '')
        .trim();

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.6,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Root cause: placing streak label, status chip, switch, and menu in a
          // single horizontal Row left <40px for the habit title when the desktop
          // window narrowed. Below 480px we move metadata & status onto a clean
          // wrapped second row so the habit name retains generous readable width.
          final isCompact = constraints.maxWidth < 480;

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 4.0),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AxisColors.surfaceLowest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AxisColors.borderSubtle, width: 1),
            ),
            child: isCompact
                ? _buildCompactLayout(
                    context: context,
                    isArabic: isArabic,
                    habitColor: habitColor,
                    scheduleLabel: scheduleLabel,
                    categoryLabel: categoryLabel,
                    pausedLabel: pausedLabel,
                    senderHandle: senderHandle,
                  )
                : _buildWideLayout(
                    context: context,
                    isArabic: isArabic,
                    habitColor: habitColor,
                    scheduleLabel: scheduleLabel,
                    categoryLabel: categoryLabel,
                    pausedLabel: pausedLabel,
                    senderHandle: senderHandle,
                  ),
          );
        },
      ),
    );
  }

  Widget _buildWideLayout({
    required BuildContext context,
    required bool isArabic,
    required Color habitColor,
    required String scheduleLabel,
    required String categoryLabel,
    required String pausedLabel,
    required String senderHandle,
  }) {
    return Row(
      children: [
        _buildCheckbox(habitColor),
        const SizedBox(width: 10),
        _buildColorBar(habitColor),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: onEditHabit,
            borderRadius: BorderRadius.circular(4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHabitTitle(maxLines: 1),
                const SizedBox(height: 2),
                _buildSubtitleWrap(
                  scheduleLabel: scheduleLabel,
                  categoryLabel: categoryLabel,
                  pausedLabel: pausedLabel,
                  senderHandle: senderHandle,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        ..._buildStatusBadges(isArabic: isArabic, compact: false),
        const SizedBox(width: 8),
        _buildEnableSwitch(isArabic: isArabic, habitColor: habitColor),
        const SizedBox(width: 6),
        _buildOptionsMenu(context: context, isArabic: isArabic),
      ],
    );
  }

  Widget _buildCompactLayout({
    required BuildContext context,
    required bool isArabic,
    required Color habitColor,
    required String scheduleLabel,
    required String categoryLabel,
    required String pausedLabel,
    required String senderHandle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildCheckbox(habitColor),
            const SizedBox(width: 10),
            _buildColorBar(habitColor),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: onEditHabit,
                borderRadius: BorderRadius.circular(4),
                child: _buildHabitTitle(maxLines: 2),
              ),
            ),
            const SizedBox(width: 8),
            _buildEnableSwitch(isArabic: isArabic, habitColor: habitColor),
            const SizedBox(width: 4),
            _buildOptionsMenu(context: context, isArabic: isArabic),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 33),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildSubtitleWrap(
                scheduleLabel: scheduleLabel,
                categoryLabel: categoryLabel,
                pausedLabel: pausedLabel,
                senderHandle: senderHandle,
              ),
              ..._buildStatusBadges(isArabic: isArabic, compact: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckbox(Color habitColor) {
    return DesktopCheckbox(
      value: isDone,
      color: isEnabled ? habitColor : AxisColors.textDim,
      onChanged: isEnabled ? onToggleDone : null,
    );
  }

  Widget _buildColorBar(Color habitColor) {
    return Container(
      width: 3,
      height: 24,
      decoration: BoxDecoration(
        color: isEnabled ? habitColor : AxisColors.textDim,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHabitTitle({required int maxLines}) {
    return Text(
      habit.name,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: AxisFonts.getFont(
        'Geist',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        decoration: isDone ? TextDecoration.lineThrough : null,
        color: !isEnabled
            ? AxisColors.textDim
            : (isDone ? AxisColors.textDim : AxisColors.textHigh),
      ),
    );
  }

  Widget _buildSubtitleWrap({
    required String scheduleLabel,
    required String categoryLabel,
    required String pausedLabel,
    required String senderHandle,
  }) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        if (senderHandle.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: AxisColors.primarySoft.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '@$senderHandle',
              style: AxisFonts.spaceGrotesk(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: AxisColors.primarySoft,
              ),
            ),
          ),
        Text(
          '$scheduleLabel  ·  $categoryLabel$pausedLabel',
          style: AxisFonts.getFont('Geist', fontSize: 11, color: AxisColors.textDim),
        ),
        if (habit.remindTime != null &&
            habit.remindTime!.trim().isNotEmpty &&
            isEnabled) ...[
          Text(
            '·',
            style: AxisFonts.getFont('Geist', fontSize: 11, color: AxisColors.textDim),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 11, color: AxisColors.textMuted),
              const SizedBox(width: 3),
              Text(
                habit.remindTime!,
                style: AxisFonts.getFont(
                  'Geist',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AxisColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  List<Widget> _buildStatusBadges({
    required bool isArabic,
    required bool compact,
  }) {
    if (!isEnabled) {
      return [
        TelemetryChip(
          label: isArabic ? 'متوقفة مؤقتاً' : 'Paused',
          color: AxisColors.textDim,
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        ),
      ];
    }

    final streakLabel = isArabic
        ? (compact
            ? '${habit.streakDays} أيام'
            : 'استمرارية ${habit.streakDays} أيام')
        : (compact
            ? '${habit.streakDays}d'
            : '${habit.streakDays}d consistency');

    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department_rounded,
              size: 14, color: AxisColors.warning),
          const SizedBox(width: 2),
          Text(
            streakLabel,
            style: AxisFonts.spaceGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AxisColors.warning,
            ),
          ),
        ],
      ),
      if (!compact) const SizedBox(width: 8),
      TelemetryChip(
        label: isDone
            ? (isArabic ? 'تم' : 'Done')
            : (isArabic ? 'مجدولة' : 'Scheduled'),
        color: isDone ? AxisColors.tertiary : AxisColors.textDim,
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      ),
    ];
  }

  Widget _buildEnableSwitch({
    required bool isArabic,
    required Color habitColor,
  }) {
    return Tooltip(
      message: isEnabled
          ? (isArabic ? 'إيقاف العادة مؤقتاً' : 'Pause habit')
          : (isArabic ? 'تفعيل العادة' : 'Activate habit'),
      child: SizedBox(
        height: 20,
        width: 32,
        child: FittedBox(
          fit: BoxFit.contain,
          child: Switch(
            value: isEnabled,
            activeThumbColor: habitColor,
            activeTrackColor: habitColor.withValues(alpha: 0.35),
            inactiveThumbColor: AxisColors.textDim,
            inactiveTrackColor: AxisColors.surfaceHigh,
            onChanged: onToggleEnabled,
          ),
        ),
      ),
    );
  }

  Widget _buildOptionsMenu({
    required BuildContext context,
    required bool isArabic,
  }) {
    return DesktopHabitOptionsMenu(
      habit: habit,
      onEditHabit: onEditHabit,
      onDeleteHabit: onDeleteHabit,
    );
  }
}
