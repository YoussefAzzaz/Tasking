import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:axis/core/router.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/data/adhan_alarm_service.dart';
import 'package:axis/data/prayer_time_service.dart';
import 'package:axis/ui/habits/widgets/fajr_alarm_dialog.dart';
import 'package:axis/ui/prayers/adhan_alarm_presentation.dart';

/// Unified full-screen Adhan alarm overlay shared identically across all 5 prayers
/// (Fajr, Dhuhr, Asr, Maghrib, Isha), guaranteed to mount at most one active route
/// and remove that exact route cleanly on dismiss, snooze, or audio completion.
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
  static Route<dynamic>? _activeRoute;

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
    // could push stacked AdhanFullScreenAlarm routes. Guard with _routeActive,
    // _activeRoute, and service flag, and consume pending metadata immediately.
    if (_routeActive ||
        _activeRoute != null ||
        AdhanAlarmService().isFullScreenAlarmShowing) {
      return;
    }
    _routeActive = true;
    AdhanAlarmService().isFullScreenAlarmShowing = true;
    AdhanAlarmService().consumeActiveAdhanInfo();

    final normalized = resolvePrayerPresentation(
      prayerName: prayerName,
      prayerNameAr: prayerNameAr,
      prayerId: prayerId,
    );

    final targetCtx = rootNavigatorKey.currentContext ?? context;
    final route = PageRouteBuilder<void>(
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
      transitionDuration: const Duration(milliseconds: 250),
    );
    _activeRoute = route;

    Navigator.of(targetCtx, rootNavigator: true).push(route).then((_) {
      if (_activeRoute == route) {
        _activeRoute = null;
      }
      _routeActive = false;
      AdhanAlarmService().isFullScreenAlarmShowing = false;
    });
  }

  static void _removeRouteSafely(Route<dynamic>? route, [BuildContext? fallbackCtx]) {
    if (route == null || !route.isActive) return;
    final nav = route.navigator ??
        (fallbackCtx != null
            ? Navigator.of(fallbackCtx, rootNavigator: true)
            : rootNavigatorKey.currentState);
    if (nav == null) return;
    try {
      if (route.isCurrent) {
        nav.pop();
      } else {
        nav.removeRoute(route);
      }
    } catch (_) {}
  }

  /// Closes any currently displaying full-screen Adhan overlay cleanly without
  /// touching unrelated routes on the user's navigation stack.
  static void dismissCurrent([BuildContext? context]) {
    _routeActive = false;
    AdhanAlarmService().isFullScreenAlarmShowing = false;
    unawaited(AdhanAlarmService().stopAlarmSound());

    final route = _activeRoute;
    _activeRoute = null;
    if (route != null) {
      // Root cause: previously called rootNav.pop() blindly, which either failed
      // to dismiss AdhanFullScreenAlarm when a dialog sat on top of it, or popped
      // an unrelated user screen if the Adhan route was already closed.
      _removeRouteSafely(route, context);
    }
  }

  @override
  State<AdhanFullScreenAlarm> createState() => _AdhanFullScreenAlarmState();
}

class _AdhanFullScreenAlarmState extends State<AdhanFullScreenAlarm>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _isDismissing = false;
  bool _isAudioMuted = false;

  String? get _prayerCode =>
      AdhanAlarmService.canonicalPrayerCode(widget.prayerId ?? widget.prayerName);

  bool get _isFajr => _prayerCode == 'fajr';

  bool get _useFajrChallenge =>
      _isFajr && AdhanAlarmService().fajrAlarmEnabled;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    AdhanAlarmService().onDismissOverlayRequested = _dismissFromExternalEvent;
    AdhanAlarmService().startAlarmSound(
      isFajr: _isFajr,
      prayerCode: _prayerCode,
    );
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    if (AdhanAlarmService().onDismissOverlayRequested == _dismissFromExternalEvent) {
      AdhanAlarmService().onDismissOverlayRequested = null;
    }
    if (!_isDismissing && AdhanAlarmService().isAlarmRinging) {
      unawaited(AdhanAlarmService().stopAlarmSound());
    }
    AdhanFullScreenAlarm._routeActive = false;
    AdhanAlarmService().isFullScreenAlarmShowing = false;
    _pulseController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _dismissFromExternalEvent() {
    if (!mounted || _isDismissing) return;
    _isDismissing = true;
    final selfRoute = ModalRoute.of(context);
    if (AdhanFullScreenAlarm._activeRoute == selfRoute) {
      AdhanFullScreenAlarm._activeRoute = null;
    }
    AdhanFullScreenAlarm._routeActive = false;
    AdhanAlarmService().isFullScreenAlarmShowing = false;
    AdhanFullScreenAlarm._removeRouteSafely(selfRoute, context);
  }

  void _silenceSound() {
    if (_isAudioMuted) return;
    HapticFeedback.lightImpact();
    setState(() => _isAudioMuted = true);
    unawaited(AdhanAlarmService().stopAlarmSound());
  }

  Future<void> _dismiss({bool snoozeFajr = false}) async {
    if (_isDismissing) return;
    _isDismissing = true;
    HapticFeedback.lightImpact();

    final selfRoute = ModalRoute.of(context);
    if (AdhanFullScreenAlarm._activeRoute == selfRoute) {
      AdhanFullScreenAlarm._activeRoute = null;
    }
    AdhanFullScreenAlarm._routeActive = false;

    if (snoozeFajr) {
      unawaited(AdhanAlarmService().snoozeFajrAlarm());
    } else {
      unawaited(AdhanAlarmService().dismissAdhan(
        prayerName: widget.prayerName,
        prayerId: widget.prayerId,
      ));
    }

    if (!mounted) return;
    // Root cause: when the user was inside the app, awaiting DB/notification work
    // or popping blindly via rootNav.pop() could leave the prayer screen visible.
    // Remove this exact route immediately.
    AdhanFullScreenAlarm._removeRouteSafely(selfRoute, context);
  }

  Future<void> _dismissAndMarkDone() async {
    HapticFeedback.mediumImpact();
    final targetId = widget.prayerId ?? _prayerCode;
    // Optimistic UI: stop sound & close the overlay immediately so the user
    // never sees the prayer screen freeze while SQLite/alarms update.
    await _dismiss();
    if (targetId != null && targetId.isNotEmpty) {
      unawaited(PrayerTimeService().togglePrayer(targetId, true));
    }
  }

  void _openFajrWakeUpCheck() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => FajrAlarmDialog(
        onAlarmDismissed: () => unawaited(_dismiss()),
        onSnooze: () => unawaited(_dismiss(snoozeFajr: true)),
      ),
    );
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
      canPop: !_useFajrChallenge,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_isDismissing) {
          _isDismissing = true;
          AdhanFullScreenAlarm._activeRoute = null;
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
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          key: const ValueKey('adhan_mute_sound_button'),
                          tooltip: isArabic ? 'كتم الصوت' : 'Silence sound',
                          onPressed: _isAudioMuted ? null : _silenceSound,
                          icon: Icon(
                            _isAudioMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            color: _isAudioMuted
                                ? AxisColors.textDim
                                : AxisColors.textMuted,
                          ),
                        ),
                        if (!_useFajrChallenge)
                          IconButton(
                            key: const ValueKey('adhan_top_close_button'),
                            tooltip: isArabic ? 'إغلاق' : 'Close',
                            onPressed: () => _dismiss(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AxisColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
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
                            AdhanPrayerBodyDetails(
                              isArabic: isArabic,
                              displayName: displayName,
                              prayerTime: widget.prayerTime,
                              accent: meta.accent,
                            ),
                            const Spacer(flex: 3),
                            AdhanPrimaryActionButton(
                              useFajrChallenge: _useFajrChallenge,
                              isArabic: isArabic,
                              accent: meta.accent,
                              onFajrChallenge: _openFajrWakeUpCheck,
                              onFajrSnooze: () => _dismiss(snoozeFajr: true),
                              onDismiss: () => _dismiss(),
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: _dismissAndMarkDone,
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
          ],
        ),
      ),
    );
  }
}
