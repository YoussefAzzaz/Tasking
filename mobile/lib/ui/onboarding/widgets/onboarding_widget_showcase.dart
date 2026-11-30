import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';

/// Illustrations of the three Android home screen widgets plus how to add them.
/// The previews are structural drawings (no sample data); the real widgets are
/// fed live by `AppWidgetSyncService`.
class OnboardingWidgetShowcase extends StatelessWidget {
  const OnboardingWidgetShowcase({super.key, required this.accent});

  final Color accent;

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MiniWidget(
                label: l10n.onboardingWidgetTasks,
                color: AxisColors.primary,
                body: const _TasksPreview(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MiniWidget(
                label: l10n.onboardingWidgetPrayer,
                color: AxisColors.tertiary,
                body: const _PrayerPreview(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MiniWidget(
                label: l10n.onboardingWidgetHabits,
                color: AxisColors.warning,
                body: const _HabitsPreview(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _WidgetBannerNote(
          accent: accent,
          icon: _isAndroid ? Icons.touch_app_rounded : Icons.info_outline_rounded,
          text: _isAndroid
              ? '${l10n.onboardingWidgetHowTo}${l10n.onboardingWidgetHint}'
              : l10n.onboardingWidgetsAndroidOnly,
          borderColor: _isAndroid
              ? accent.withValues(alpha: 0.4)
              : AxisColors.borderSubtle,
        ),
      ],
    );
  }
}

class _MiniWidget extends StatelessWidget {
  const _MiniWidget({
    required this.label,
    required this.color,
    required this.body,
  });

  final String label;
  final Color color;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AxisColors.surfaceLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: SizedBox(height: 46, child: body)),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AxisFonts.getFont(
                'Geist',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AxisColors.textHigh,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _bar(Color color, {double fraction = 1, double height = 6}) {
  return FractionallySizedBox(
    widthFactor: fraction,
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height),
      ),
    ),
  );
}

class _TasksPreview extends StatelessWidget {
  const _TasksPreview();

  @override
  Widget build(BuildContext context) {
    const dim = Color(0x33FFFFFF);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _bar(AxisColors.primary, fraction: 0.6, height: 5),
        _bar(dim, fraction: 0.9),
        _bar(dim, fraction: 0.7),
        _bar(dim, fraction: 0.8),
      ],
    );
  }
}

class _PrayerPreview extends StatelessWidget {
  const _PrayerPreview();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 5; i++)
          Container(
            width: 8,
            height: 18.0 + (i.isEven ? 14 : 4),
            decoration: BoxDecoration(
              color: i == 2
                  ? AxisColors.tertiary
                  : AxisColors.tertiary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _HabitsPreview extends StatelessWidget {
  const _HabitsPreview();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Icon(Icons.local_fire_department_rounded,
            size: 22, color: AxisColors.warning),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < 3 ? AxisColors.warning : Colors.transparent,
                  border: Border.all(color: AxisColors.warning, width: 1.5),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _WidgetBannerNote extends StatelessWidget {
  const _WidgetBannerNote({
    required this.accent,
    required this.icon,
    required this.text,
    required this.borderColor,
  });

  final Color accent;
  final IconData icon;
  final String text;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AxisColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AxisFonts.getFont(
                'Geist',
                fontSize: 13,
                height: 1.4,
                color: AxisColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
