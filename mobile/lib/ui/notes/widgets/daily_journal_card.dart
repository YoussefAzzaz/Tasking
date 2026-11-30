import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/widgets.dart';
import 'package:axis/data/note_repository.dart';
import 'daily_journal_logged_section.dart';
import 'daily_journal_prompt_section.dart';

/// Inspiring, serene Daily Journal widget for the main dashboard.
/// Adapts cleanly from narrow desktop cards and 320px mobile viewports up to
/// wide split dashboards without cramping headers, mood chips, or CTA buttons.
class DailyJournalCard extends StatelessWidget {
  const DailyJournalCard({
    super.key,
    required this.todayJournal,
    required this.onOpenTodayJournal,
    required this.onStartNewJournal,
    this.onStartNewJournalWithPrompt,
    this.onAppendToTodayJournal,
    this.streak = 0,
  });

  final Note? todayJournal;
  final void Function(Note note) onOpenTodayJournal;
  final VoidCallback onStartNewJournal;
  final void Function({String? initialMood, String? initialPrompt})?
      onStartNewJournalWithPrompt;
  final void Function(Note note)? onAppendToTodayJournal;
  final int streak;

  void _handleStart({String? initialMood, String? initialPrompt}) {
    if (onStartNewJournalWithPrompt != null) {
      onStartNewJournalWithPrompt!(
        initialMood: initialMood,
        initialPrompt: initialPrompt,
      );
    } else {
      onStartNewJournal();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context).isArabic;
    final now = DateTime.now();
    final dateStr = context.formatDate(now, 'EEEE, MMM d');
    final hasEntry = todayJournal != null;
    final hour = now.hour;

    final isMorning = hour >= 4 && hour < 12;
    final isAfternoon = hour >= 12 && hour < 18;

    final Color themeAccent = hasEntry
        ? AxisColors.tertiary
        : (isMorning
            ? const Color(0xFFF59E0B)
            : (isAfternoon
                ? const Color(0xFF0EA5E9)
                : const Color(0xFF818CF8)));

    final IconData timeIcon = hasEntry
        ? Icons.auto_stories_rounded
        : (isMorning
            ? Icons.wb_twilight_rounded
            : (isAfternoon
                ? Icons.wb_sunny_rounded
                : Icons.nightlight_round));

    final String timeSubBadge = hasEntry
        ? (isArabic ? 'تم تسجيل يومية اليوم' : "TODAY'S JOURNAL LOGGED")
        : (isMorning
            ? (isArabic ? 'نية الصباح والتركيز' : 'MORNING INTENTION')
            : (isAfternoon
                ? (isArabic ? 'محطة منتصف اليوم' : 'MIDDAY CHECKPOINT')
                : (isArabic ? 'تأملات وحصاد المساء' : 'EVENING REFLECTION')));

    return AxisCard(
      tier: GlassTier.two,
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final stackHeaderMeta = availableWidth < 250;

          final titleCluster = Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: themeAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: themeAccent.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Icon(timeIcon, color: themeAccent, size: 15),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isArabic ? 'اليوميات اليومية' : 'DAILY JOURNAL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: hasEntry ? AxisColors.textHigh : themeAccent,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      timeSubBadge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: hasEntry
                            ? AxisColors.tertiary
                            : AxisColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final metaCluster = Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (streak > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AxisColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AxisColors.warning.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 12,
                        color: AxisColors.warning,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${streak}d',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AxisColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                dateStr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: AxisColors.textDim,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (stackHeaderMeta) ...[
                titleCluster,
                const SizedBox(height: 6),
                metaCluster,
              ] else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: titleCluster),
                    const SizedBox(width: 8),
                    Flexible(child: metaCluster),
                  ],
                ),
              const SizedBox(height: 10),
              if (hasEntry)
                DailyJournalLoggedSection(
                  todayJournal: todayJournal!,
                  availableWidth: availableWidth,
                  onOpenTodayJournal: onOpenTodayJournal,
                  onAppendToTodayJournal: onAppendToTodayJournal,
                )
              else
                DailyJournalPromptSection(
                  isMorning: isMorning,
                  isAfternoon: isAfternoon,
                  themeAccent: themeAccent,
                  availableWidth: availableWidth,
                  onStart: _handleStart,
                ),
            ],
          );
        },
      ),
    );
  }
}
