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

/// Primary dismissal / Fajr challenge button shared by [AdhanFullScreenAlarm].
class AdhanPrimaryActionButton extends StatelessWidget {
  const AdhanPrimaryActionButton({
    super.key,
    required this.isFajr,
    required this.isArabic,
    required this.accent,
    required this.onFajrChallenge,
    required this.onDismiss,
  });

  final bool isFajr;
  final bool isArabic;
  final Color accent;
  final VoidCallback onFajrChallenge;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    if (isFajr) {
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: onFajrChallenge,
          icon: const Icon(Icons.psychology_rounded, size: 22, color: AxisColors.warning),
          label: Text(
            isArabic
                ? 'تحدي الاستيقاظ لإيقاف المنبه'
                : 'Wake Up Challenge to Stop Alarm',
            style: AxisFonts.spaceGrotesk(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AxisColors.textHigh,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AxisColors.danger.withValues(alpha: 0.25),
            foregroundColor: AxisColors.textHigh,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AxisColors.danger, width: 1.5),
            ),
            elevation: 0,
          ),
        ),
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
