import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:axis/core/router.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/data/adhan_alarm_service.dart';
import 'package:axis/data/prayer_time_service.dart';
import 'package:axis/ui/habits/widgets/fajr_alarm_dialog.dart';
import 'package:axis/ui/prayers/adhan_alarm_presentation.dart';

/// Unified full-screen Adhan alarm overlay shared identically across all 5 prayers
/// (Fajr, Dhuhr, Asr, Maghrib, Isha), guaranteed to mount at most one active route.
class AdhanFullScreenAlarm extends StatefulWidget {
  final String prayerName;
  final String prayerNameAr;
  final String prayerTime;
  final String? prayerId;

  const AdhanFullScreenAlarm({
    super.key,
    required this.prayerName,
    required this.prayerNameAr,
    required this.prayerTime,
    this.prayerId,
  });

  static bool _routeActive = false;

  static AdhanPrayerPresentation resolvePrayerPresentation({
    required String prayerName,
    required String prayerNameAr,
    String? prayerId,
  }) =>
      AdhanPrayerPresentation.resolve(
        prayerName: prayerName,
        prayerNameAr: prayerNameAr,
        prayerId: prayerId,
      );

  /// Shows the full-screen Adhan alarm as a single root-level route overlay.
  static void show(
    BuildContext context, {
    required String prayerName,
    required String prayerNameAr,
    required String prayerTime,
    String? prayerId,
  }) {
    // Root cause: AppShell/SplashScreen and concurrent native/notification triggers
    // could push two stacked AdhanFullScreenAlarm routes (notably at Isha).
    // Guard with both _routeActive and service flag, and consume pending metadata immediately.
    if (_routeActive || AdhanAlarmService().isFullScreenAlarmShowing) return;
    _routeActive = true;
    AdhanAlarmService().isFullScreenAlarmShowing = true;
    AdhanAlarmService().consumeActiveAdhanInfo();

    final normalized = resolvePrayerPresentation(
      prayerName: prayerName,
      prayerNameAr: prayerNameAr,
      prayerId: prayerId,
    );

    final targetCtx = rootNavigatorKey.currentContext ?? context;
    Navigator.of(targetCtx, rootNavigator: true)
        .push(
      PageRouteBuilder(
        settings: const RouteSettings(name: '/adhan_alarm'),
        opaque: true,
        barrierDismissible: false,
        pageBuilder: (context, animation, secondaryAnimation) {
          return AdhanFullScreenAlarm(
            prayerName: normalized.nameEn,
            prayerNameAr: normalized.nameAr,
            prayerTime: prayerTime,
            prayerId: prayerId,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    )
        .then((_) {
      _routeActive = false;
      AdhanAlarmService().isFullScreenAlarmShowing = false;
    });
  }

  /// Closes any currently displaying full-screen Adhan overlay cleanly.
  static void dismissCurrent([BuildContext? context]) {
    _routeActive = false;
    AdhanAlarmService().stopAlarmSound();
    final ctx = context ?? rootNavigatorKey.currentContext;
    if (ctx == null) return;
    try {
      final rootNav = Navigator.of(ctx, rootNavigator: true);
      if (rootNav.canPop()) {
        rootNav.pop();
        return;
      }
    } catch (_) {}
    try {
      if (Navigator.of(ctx).canPop()) {
        Navigator.of(ctx).pop();
        return;
      }
    } catch (_) {}
    try {
      ctx.go('/today');
    } catch (_) {}
  }

  @override
  State<AdhanFullScreenAlarm> createState() => _AdhanFullScreenAlarmState();
}

class _AdhanFullScreenAlarmState extends State<AdhanFullScreenAlarm>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    AdhanAlarmService().startAlarmSound();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    AdhanFullScreenAlarm._routeActive = false;
    AdhanAlarmService().isFullScreenAlarmShowing = false;
    _pulseController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  bool get _isFajr =>
      AdhanAlarmService.canonicalPrayerCode(widget.prayerId ?? widget.prayerName) ==
      'fajr';

  Future<void> _dismiss({bool scheduleFajrAwakeCheck = false}) async {
    if (_isDismissing) return;
    _isDismissing = true;
    HapticFeedback.lightImpact();

    AdhanFullScreenAlarm._routeActive = false;
    unawaited(AdhanAlarmService().dismissAdhan(
      prayerName: widget.prayerName,
      prayerId: widget.prayerId,
      scheduleFajrAwakeCheck: scheduleFajrAwakeCheck,
    ));

    if (!mounted) return;
    try {
      final rootNav = Navigator.of(context, rootNavigator: true);
      if (rootNav.canPop()) {
        rootNav.pop();
        return;
      }
    } catch (_) {}
    try {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
        return;
      }
    } catch (_) {}
    try {
      context.go('/today');
    } catch (_) {
      try {
        rootNavigatorKey.currentContext?.go('/today');
      } catch (_) {}
    }
  }

  Future<void> _dismissAndMarkDone() async {
    HapticFeedback.mediumImpact();
    final targetId = widget.prayerId ??
        AdhanAlarmService.canonicalPrayerCode(widget.prayerName);
    if (targetId != null && targetId.isNotEmpty) {
      await PrayerTimeService().togglePrayer(targetId, true);
    }
    await _dismiss(scheduleFajrAwakeCheck: false);
  }

  void _openFajrWakeUpChallenge({required bool markDoneOnComplete}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FajrAlarmDialog(
        showFollowupNotice: !markDoneOnComplete,
        onAlarmDismissed: () {
          if (markDoneOnComplete) {
            unawaited(_dismissAndMarkDone());
          } else {
            unawaited(_dismiss(scheduleFajrAwakeCheck: true));
          }
        },
      ),
    );
  }

  Future<void> _handleMarkDone() async {
    // Root cause: Fajr previously allowed bypassing the arithmetic challenge via
    // a 1-tap confirmation dialog under Mark as Prayed. Require completing the
    // full wake-up challenge before dismissing Fajr in all paths.
    if (_isFajr) {
      _openFajrWakeUpChallenge(markDoneOnComplete: true);
      return;
    }
    await _dismissAndMarkDone();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final meta = AdhanFullScreenAlarm.resolvePrayerPresentation(
      prayerName: widget.prayerName,
      prayerNameAr: widget.prayerNameAr,
      prayerId: widget.prayerId,
    );
    final displayName = isArabic ? meta.nameAr : meta.nameEn;

    return PopScope(
      canPop: !_isFajr,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_isFajr) {
          AdhanFullScreenAlarm._routeActive = false;
          unawaited(AdhanAlarmService().dismissAdhan(
            prayerName: meta.nameEn,
            prayerId: widget.prayerId,
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AxisColors.surfaceLowest,
        body: Stack(
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                final opacity = 0.14 + (_pulseController.value * 0.1);
                return Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.2,
                      colors: [
                        meta.accent.withValues(alpha: opacity),
                        AxisColors.surfaceLowest,
                      ],
                    ),
                  ),
                );
              },
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(flex: 2),
                      AdhanPrayerEmblem(
                        animation: _pulseController,
                        icon: meta.icon,
                        accent: meta.accent,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        isArabic ? 'حان وقت الصلاة' : 'PRAYER TIME',
                        style: AxisFonts.spaceGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: isArabic ? 0 : 2.8,
                          color: meta.accent.withValues(alpha: 0.85),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: meta.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: meta.accent.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          widget.prayerTime,
                          textDirection: TextDirection.ltr,
                          style: AxisFonts.jetBrainsMono(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: meta.accent,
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
                          color: meta.accent.withValues(alpha: 0.6),
                        ),
                      ),
                      const Spacer(flex: 3),
                      AdhanPrimaryActionButton(
                        isFajr: _isFajr,
                        isArabic: isArabic,
                        accent: meta.accent,
                        onFajrChallenge: () =>
                            _openFajrWakeUpChallenge(markDoneOnComplete: false),
                        onDismiss: () => _dismiss(),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: _handleMarkDone,
                        icon: Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: AxisColors.success.withValues(alpha: 0.9),
                        ),
                        label: Text(
                          isArabic ? 'تم — تمت الصلاة' : 'Mark as Prayed',
                          style: AxisFonts.getFont(
                            'Geist',
                            fontSize: 14,
                            color: AxisColors.success.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
