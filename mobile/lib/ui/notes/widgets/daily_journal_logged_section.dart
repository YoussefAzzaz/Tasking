import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/widgets.dart';
import 'package:axis/data/note_repository.dart';

/// Logged-entry body and action bar rendered inside [DailyJournalCard].
class DailyJournalLoggedSection extends StatelessWidget {
  const DailyJournalLoggedSection({
    super.key,
    required this.todayJournal,
    required this.availableWidth,
    required this.onOpenTodayJournal,
    this.onAppendToTodayJournal,
  });

  final Note todayJournal;
  final double availableWidth;
  final void Function(Note note) onOpenTodayJournal;
  final void Function(Note note)? onAppendToTodayJournal;

  int _computeWordCount(String text) {
    if (text.trim().isEmpty) return 0;
    return text.trim().split(RegExp(r'\s+')).length;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context).isArabic;
    final stackActions = availableWidth < 255;

    final logMoreButton = OutlinedButton.icon(
      onPressed: () {
        if (onAppendToTodayJournal != null) {
          onAppendToTodayJournal!(todayJournal);
        } else {
          onOpenTodayJournal(todayJournal);
        }
      },
      icon: const Icon(Icons.add_circle_outline_rounded, size: 14),
      label: Text(
        isArabic ? 'تسجيل أحداث إضافية' : 'Log More Events',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        foregroundColor: AxisColors.secondary,
        side: BorderSide(color: AxisColors.secondary.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      ),
    );

    final viewEntryButton = ElevatedButton.icon(
      onPressed: () => onOpenTodayJournal(todayJournal),
      icon: const Icon(Icons.menu_book_rounded, size: 14),
      label: Text(
        isArabic ? 'عرض التدوينة' : 'View Entry',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        backgroundColor: AxisColors.surfaceHigh,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF070F1E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AxisColors.tertiary.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 3.5,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AxisColors.tertiary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AutoDirectionText(
                      todayJournal.title.isNotEmpty
                          ? todayJournal.title
                          : (isArabic ? 'يومية اليوم' : 'Today\'s Journal'),
                      style: const TextStyle(
                        color: AxisColors.textHigh,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              AutoDirectionText(
                todayJournal.bodyMd.isNotEmpty
                    ? todayJournal.bodyMd
                        .replaceAll(RegExp(r'#+\s*'), '')
                        .replaceAll(RegExp(r'\*\*|__'), '')
                        .trim()
                    : (isArabic
                        ? 'تم تسجيل أحداث اليوم.'
                        : 'Events recorded for today.'),
                style: const TextStyle(
                  color: AxisColors.textMuted,
                  fontSize: 11.5,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              // Root cause: rigid Row with Spacer overflowed horizontally when
              // the card narrowed; Wrap preserves all metadata cleanly.
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (todayJournal.mood != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AxisColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: AxisColors.warning.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 11,
                            color: AxisColors.warning,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            todayJournal.mood!,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: AxisColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: AxisColors.surfaceHigh.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_note_rounded,
                          size: 11,
                          color: AxisColors.textDim,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${_computeWordCount(todayJournal.bodyMd)} ${isArabic ? 'كلمة' : 'words'}',
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: AxisColors.textDim,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DateFormat('hh:mm a').format(todayJournal.createdAt.toLocal()),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AxisColors.textDim,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (stackActions) ...[
          logMoreButton,
          const SizedBox(height: 6),
          viewEntryButton,
        ] else
          Row(
            children: [
              Expanded(child: logMoreButton),
              const SizedBox(width: 8),
              Expanded(child: viewEntryButton),
            ],
          ),
      ],
    );
  }
}
