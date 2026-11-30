import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/data/adhan_alarm_service.dart';

/// Canonical visual metadata for all 5 daily prayers on the Adhan full-screen overlay.
class AdhanPrayerPresentation {
  const AdhanPrayerPresentation({
    required this.code,
    required this.nameEn,
    required this.nameAr,
    required this.icon,
    required this.accent,
  });

  final String code;
  final String nameEn;
  final String nameAr;
  final IconData icon;
  final Color accent;

  /// Resolves consistent display name, Arabic label, icon, and accent across
  /// all 5 prayers regardless of casing or ID prefixes.
  static AdhanPrayerPresentation resolve({
    required String prayerName,
    required String prayerNameAr,
    String? prayerId,
  }) {
    final lookup = (prayerId != null && prayerId.isNotEmpty) ? prayerId : prayerName;
    final code = AdhanAlarmService.canonicalPrayerCode(lookup) ??
        AdhanAlarmService.canonicalPrayerCode(prayerName) ??
        prayerName.trim().toLowerCase();
    final canonicalEn = AdhanAlarmService.canonicalPrayerName(
      code.isNotEmpty ? code : prayerName,
    );
    final canonicalAr = prayerNameAr.trim().isNotEmpty &&
            prayerNameAr.trim().toLowerCase() != canonicalEn.toLowerCase()
        ? prayerNameAr
        : AdhanAlarmService.canonicalPrayerNameAr(canonicalEn);

    return switch (code) {
      'fajr' => const AdhanPrayerPresentation(
          code: 'fajr',
          nameEn: 'Fajr',
          nameAr: 'الفجر',
          icon: Icons.wb_twilight_rounded,
          accent: AxisColors.secondary,
        ),
      'dhuhr' => const AdhanPrayerPresentation(
          code: 'dhuhr',
          nameEn: 'Dhuhr',
          nameAr: 'الظهر',
          icon: Icons.wb_sunny_rounded,
          accent: AxisColors.warningBright,
        ),
      'asr' => const AdhanPrayerPresentation(
          code: 'asr',
          nameEn: 'Asr',
          nameAr: 'العصر',
          icon: Icons.wb_sunny_outlined,
          accent: Color(0xFFF97316),
        ),
      'maghrib' => const AdhanPrayerPresentation(
          code: 'maghrib',
          nameEn: 'Maghrib',
          nameAr: 'المغرب',
          icon: Icons.nights_stay_rounded,
          accent: AxisColors.danger,
        ),
      'isha' => const AdhanPrayerPresentation(
          code: 'isha',
          nameEn: 'Isha',
          nameAr: 'العشاء',
          icon: Icons.dark_mode_rounded,
          accent: AxisColors.primary,
        ),
      _ => AdhanPrayerPresentation(
          code: code,
          nameEn: canonicalEn,
          nameAr: canonicalAr,
          icon: Icons.mosque_rounded,
          accent: AxisColors.secondary,
        ),
    };
  }
}

/// Pulsing circular emblem rendered at the top of [AdhanFullScreenAlarm].
class AdhanPrayerEmblem extends StatelessWidget {
  const AdhanPrayerEmblem({
    super.key,
    required this.animation,
    required this.icon,
    required this.accent,
  });

  final Animation<double> animation;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final scale = 1.0 + (animation.value * 0.08);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.14),
              border: Border.all(
                color: accent.withValues(alpha: 0.55),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.3),
                  blurRadius: 28,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Icon(icon, size: 44, color: accent),
          ),
        );
      },
    );
  }
}

/// Prayer title, formatted time pill, and Quranic reminder rendered in [AdhanFullScreenAlarm].
class AdhanPrayerBodyDetails extends StatelessWidget {
  const AdhanPrayerBodyDetails({
    super.key,
    required this.isArabic,
    required this.displayName,
    required this.prayerTime,
    required this.accent,
  });

  final bool isArabic;
  final String displayName;
  final String prayerTime;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isArabic ? 'حان وقت الصلاة' : 'PRAYER TIME',
          style: AxisFonts.spaceGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: isArabic ? 0 : 2.8,
            color: accent.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          displayName,
          style: AxisFonts.spaceGrotesk(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: AxisColors.textHigh,
            letterSpacing: isArabic ? 0 : 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: accent.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: Text(
            prayerTime,
            textDirection: TextDirection.ltr,
            style: AxisFonts.jetBrainsMono(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            isArabic
                ? 'حَافِظُوا عَلَى الصَّلَوَاتِ وَالصَّلَاةِ الْوُسْطَىٰ'
                : 'Guard strictly your prayers,\nespecially the middle prayer.',
            textAlign: TextAlign.center,
            style: AxisFonts.getFont(
              'Geist',
              fontSize: 13,
              color: AxisColors.textMuted,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isArabic ? '— سورة البقرة ٢٣٨' : '— Al-Baqarah 2:238',
          style: AxisFonts.getFont(
            'Geist',
            fontSize: 11,
            color: accent.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

/// Primary action controls shared by [AdhanFullScreenAlarm]:
/// - Fajr (with wake-up alarm enabled): Quick Wake-Up Check + Snooze 5 min
/// - All other prayers (or Fajr with wake-up alarm off): 1-tap Dismiss Adhan
class AdhanPrimaryActionButton extends StatelessWidget {
  const AdhanPrimaryActionButton({
    super.key,
    required this.useFajrChallenge,
    required this.isArabic,
    required this.accent,
    required this.onFajrChallenge,
    required this.onFajrSnooze,
    required this.onDismiss,
  });

  final bool useFajrChallenge;
  final bool isArabic;
  final Color accent;
  final VoidCallback onFajrChallenge;
  final VoidCallback onFajrSnooze;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    if (useFajrChallenge) {
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              key: const ValueKey('fajr_quick_check_button'),
              onPressed: onFajrChallenge,
              icon: const Icon(
                Icons.wb_twilight_rounded,
                size: 22,
                color: AxisColors.secondary,
              ),
              label: Text(
                isArabic
                    ? 'أنا مستيقظ — إيقاف المنبه'
                    : "I'm Awake — Quick Check",
                style: AxisFonts.spaceGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AxisColors.textHigh,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AxisColors.secondary.withValues(alpha: 0.2),
                foregroundColor: AxisColors.textHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AxisColors.secondary, width: 1.5),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              key: const ValueKey('fajr_snooze_button'),
              onPressed: onFajrSnooze,
              icon: const Icon(
                Icons.snooze_rounded,
                size: 20,
                color: AxisColors.textMuted,
              ),
              label: Text(
                isArabic ? 'غفوة ٥ دقائق' : 'Snooze 5 min',
                style: AxisFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AxisColors.textHigh,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AxisColors.surfaceLow,
                foregroundColor: AxisColors.textHigh,
                side: const BorderSide(color: AxisColors.borderSubtle, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onDismiss,
        icon: const Icon(Icons.close_rounded, size: 22),
        label: Text(
          isArabic ? 'إغلاق الأذان' : 'Dismiss Adhan',
          style: AxisFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AxisColors.textHigh,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: accent.withValues(alpha: 0.2),
          foregroundColor: AxisColors.textHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: accent.withValues(alpha: 0.55), width: 1.5),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
