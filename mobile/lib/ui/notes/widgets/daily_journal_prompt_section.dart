import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/l10n/app_localizations.dart';

/// Empty-state contextual prompt, mood pills, and CTA inside [DailyJournalCard].
class DailyJournalPromptSection extends StatelessWidget {
  const DailyJournalPromptSection({
    super.key,
    required this.isMorning,
    required this.isAfternoon,
    required this.themeAccent,
    required this.availableWidth,
    required this.onStart,
  });

  final bool isMorning;
  final bool isAfternoon;
  final Color themeAccent;
  final double availableWidth;
  final void Function({String? initialMood, String? initialPrompt}) onStart;

  @override
  Widget build(BuildContext context) {
    final isArabic = AppLocalizations.of(context).isArabic;
    // Root cause: forcing 4 mood pills into a single horizontal Row squished
    // each pill to ~35px on narrower desktop cards. Use a 2x2 grid below 300px.
    final useTwoByTwoMoods = availableWidth < 300;
    final showXpBadge = availableWidth >= 205;

    final pills = [
      _MoodPill(
        label: isArabic ? 'طاقة' : 'High Energy',
        icon: Icons.bolt_rounded,
        color: AxisColors.warning,
        onTap: () => onStart(initialMood: 'HIGH ENERGY'),
      ),
      _MoodPill(
        label: isArabic ? 'تركيز' : 'Deep Focus',
        icon: Icons.center_focus_strong_rounded,
        color: AxisColors.secondary,
        onTap: () => onStart(initialMood: 'CALM FOCUS'),
      ),
      _MoodPill(
        label: isArabic ? 'سكينة' : 'Calm',
        icon: Icons.spa_rounded,
        color: AxisColors.tertiary,
        onTap: () => onStart(initialMood: 'CALM FOCUS'),
      ),
      _MoodPill(
        label: isArabic ? 'تأمل' : 'Reflective',
        icon: Icons.psychology_rounded,
        color: AxisColors.primarySofter,
        onTap: () => onStart(initialMood: 'REFLECTIVE'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          isArabic
              ? 'دوّن الأحداث التي وقعت خلال يومك'
              : 'Log things that happened in your day',
          style: const TextStyle(
            color: AxisColors.textHigh,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Text(
          isMorning
              ? (isArabic
                  ? 'حدد نواياك، وأولوياتك، ورسّخ توجهك الذهني الإيجابي.'
                  : 'Set intentions, key priorities, and mindful focus.')
              : (isAfternoon
                  ? (isArabic
                      ? 'التقط ما أنجزته وأزل أي عقبات تعترض طريقك.'
                      : 'Capture what worked, decisions made, and momentum.')
                  : (isArabic
                      ? 'سجل لحظات الامتنان وأبرز المحطات قبل النوم.'
                      : 'Acknowledge growth, express gratitude, and reflect.')),
          style: const TextStyle(
            color: AxisColors.textDim,
            fontSize: 11,
            height: 1.3,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        if (useTwoByTwoMoods)
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: pills[0]),
                  const SizedBox(width: 6),
                  Expanded(child: pills[1]),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: pills[2]),
                  const SizedBox(width: 6),
                  Expanded(child: pills[3]),
                ],
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(child: pills[0]),
              const SizedBox(width: 6),
              Expanded(child: pills[1]),
              const SizedBox(width: 6),
              Expanded(child: pills[2]),
              const SizedBox(width: 6),
              Expanded(child: pills[3]),
            ],
          ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => onStart(),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  themeAccent.withValues(alpha: 0.9),
                  themeAccent.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isArabic
                        ? 'بدء تدوينة يوميات اليوم'
                        : 'Start Today\'s Journal Entry',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (showXpBadge) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stars_rounded, size: 10, color: Colors.white),
                        SizedBox(width: 2),
                        Text(
                          '+25 XP',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                // Root cause: arrow_forward_rounded auto-mirrors in RTL; ternary flipped twice.
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MoodPill extends StatelessWidget {
  const _MoodPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color.withValues(alpha: 0.22),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
