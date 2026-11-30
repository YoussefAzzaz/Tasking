import 'package:flutter/material.dart';
import 'package:axis/core/typography.dart';
import '../../../../core/theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../data/habit_category_repository.dart';
import '../../../../data/habit_repository.dart';
import '../../widgets/accent_button.dart';
import '../../widgets/desktop_card.dart';
import '../../widgets/desktop_horizontal_scroll.dart';
import '../../widgets/section_header.dart';
import 'desktop_habit_row.dart';

/// Right-hand panel for habit categorization, tracking, pausing, editing, and deletion.
class DesktopDailyHabitsCard extends StatefulWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final Function([Habit?]) onShowCreateHabitDialog;

  const DesktopDailyHabitsCard({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onShowCreateHabitDialog,
  });

  @override
  State<DesktopDailyHabitsCard> createState() => _DesktopDailyHabitsCardState();
}

class _DesktopDailyHabitsCardState extends State<DesktopDailyHabitsCard> {
  final ScrollController _habitsScrollController = ScrollController();
  final Map<String, bool> _optimisticEnabled = {};
  final Map<String, bool> _optimisticDone = {};

  @override
  void dispose() {
    _habitsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context).isArabic;
    return DesktopCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: isArabic ? 'العادات اليومية' : 'Daily Habits',
            trailing: AccentButton(
              label: isArabic ? 'عادة جديدة' : 'New Habit',
              height: 30,
              icon: Icons.add_rounded,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              onPressed: () => widget.onShowCreateHabitDialog(),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: StreamBuilder<List<HabitCategory>>(
              stream: HabitCategoryRepository().watchCategories(),
              builder: (context, catSnap) {
                final categories = catSnap.data ?? [];
                final categoryNames = [
                  'All Habits',
                  ...categories.map((c) => c.name),
                ];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DesktopHorizontalScrollView(
                      child: Row(
                        children: categoryNames.map((cat) {
                          final isSel = widget.selectedCategory == cat;
                          final displayCat = cat == 'All Habits'
                              ? (isArabic ? 'كل العادات' : 'All Habits')
                              : cat;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6.0),
                            child: GestureDetector(
                              onTap: () => widget.onCategorySelected(cat),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? AxisColors.primary.withValues(alpha: 0.25)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isSel
                                        ? AxisColors.primary
                                        : AxisColors.borderSubtle,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  displayCat,
                                  style: AxisFonts.getFont(
                                    'Geist',
                                    fontSize: 12,
                                    fontWeight: isSel
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: isSel
                                        ? AxisColors.textHigh
                                        : AxisColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: StreamBuilder<List<Habit>>(
                        stream: HabitRepository().watchHabits(),
                        builder: (context, snapshot) {
                          final allHabits = snapshot.data ?? [];
                          for (final h in allHabits) {
                            if (_optimisticEnabled.containsKey(h.id) &&
                                _optimisticEnabled[h.id] == h.isEnabled) {
                              _optimisticEnabled.remove(h.id);
                            }
                            if (_optimisticDone.containsKey(h.id) &&
                                _optimisticDone[h.id] == h.isDoneToday) {
                              _optimisticDone.remove(h.id);
                            }
                          }
                          final habits = (widget.selectedCategory == 'All Habits'
                              ? List<Habit>.from(allHabits)
                              : allHabits
                                  .where((h) =>
                                      h.category.toLowerCase() ==
                                      widget.selectedCategory.toLowerCase())
                                  .toList())
                            ..sort(HabitRepository.compareByTime);

                          if (habits.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 24.0),
                                child: Text(
                                  isArabic
                                      ? 'لا توجد عادات في هذا التصنيف. انقر على عادة جديدة لإنشائها.'
                                      : 'No habits in this category. Click New Habit to create one.',
                                  textAlign: TextAlign.center,
                                  style: AxisFonts.getFont(
                                    'Geist',
                                    fontSize: 12,
                                    color: AxisColors.textDim,
                                  ),
                                ),
                              ),
                            );
                          }

                          // Root cause: DesktopScrollBehavior attaches an implicit
                          // RawScrollbar whenever a scrollable has a controller, so
                          // wrapping ListView with Scrollbar rendered two scrollbars.
                          return Scrollbar(
                            controller: _habitsScrollController,
                            thumbVisibility: true,
                            child: ScrollConfiguration(
                              behavior: ScrollConfiguration.of(context)
                                  .copyWith(scrollbars: false),
                              child: ListView.builder(
                                controller: _habitsScrollController,
                                padding: const EdgeInsetsDirectional.only(end: 12.0),
                                itemCount: habits.length,
                                itemBuilder: (context, index) {
                                  final habit = habits[index];
                                  final isEnabled =
                                      _optimisticEnabled[habit.id] ?? habit.isEnabled;
                                  final isDone =
                                      _optimisticDone[habit.id] ?? habit.isDoneToday;
                                  return DesktopHabitRow(
                                    habit: habit,
                                    categories: categories,
                                    isEnabled: isEnabled,
                                    isDone: isDone,
                                    onToggleDone: (val) {
                                      setState(() => _optimisticDone[habit.id] = val);
                                      HabitRepository().toggleHabit(habit.id, val);
                                    },
                                    onToggleEnabled: (val) {
                                      setState(() => _optimisticEnabled[habit.id] = val);
                                      HabitRepository()
                                          .toggleHabitEnabled(habit.id, val);
                                    },
                                    onEditHabit: () =>
                                        widget.onShowCreateHabitDialog(habit),
                                    onDeleteHabit: (h) =>
                                        HabitRepository().deleteHabit(h.id),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
