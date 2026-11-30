import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:axis/core/typography.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:powersync/powersync.dart' show SyncStatus;

import '../../../core/theme.dart';
import '../../../core/l10n/locale_service.dart';
import '../../../data/auth_service.dart';
import '../../../data/friend_repository.dart';
import '../../../data/network_service.dart';
import '../../../data/powersync_db.dart';
import '../widgets/telemetry_chip.dart';
import '../widgets/desktop_live_clock.dart';

/// Animated hide/show toggle button for the desktop navigation sidebar.
class DesktopSidebarToggleButton extends StatefulWidget {
  const DesktopSidebarToggleButton({
    super.key,
    required this.isSidebarVisible,
    required this.onToggle,
  });

  final bool isSidebarVisible;
  final VoidCallback onToggle;

  @override
  State<DesktopSidebarToggleButton> createState() =>
      _DesktopSidebarToggleButtonState();
}

class _DesktopSidebarToggleButtonState
    extends State<DesktopSidebarToggleButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isAr =
        Localizations.localeOf(context).languageCode == 'ar' ||
            LocaleService().isArabic;
    final tooltip = widget.isSidebarVisible
        ? (isAr ? 'إخفاء القائمة الجانبية (Ctrl+B)' : 'Hide Sidebar (Ctrl+B)')
        : (isAr ? 'إظهار القائمة الجانبية (Ctrl+B)' : 'Show Sidebar (Ctrl+B)');

    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 300),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          key: const ValueKey('desktop_sidebar_toggle_button'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            width: 30,
            height: 28,
            decoration: BoxDecoration(
              color: _isHovered
                  ? AxisColors.surfaceHigh
                  : (widget.isSidebarVisible
                      ? AxisColors.primary.withValues(alpha: 0.14)
                      : AxisColors.surfaceLowest),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _isHovered
                    ? AxisColors.borderPrimary
                    : (widget.isSidebarVisible
                        ? AxisColors.primary.withValues(alpha: 0.35)
                        : AxisColors.borderSubtle),
                width: 1,
              ),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) {
                  return RotationTransition(
                    turns: Tween<double>(begin: 0.92, end: 1.0)
                        .animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Icon(
                  widget.isSidebarVisible
                      ? Icons.menu_open_rounded
                      : Icons.menu_rounded,
                  key: ValueKey<bool>(widget.isSidebarVisible),
                  size: 16,
                  color: widget.isSidebarVisible
                      ? AxisColors.primarySoft
                      : AxisColors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Live date & time pill rendered in the desktop titlebar.
class DesktopTitlebarClock extends StatelessWidget {
  const DesktopTitlebarClock({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DesktopLiveClock(
      builder: (context, now) {
        final dateStr = DateFormat('EEE, d MMM').format(now);
        final timeStr = DateFormat('hh:mm a').format(now);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AxisColors.surfaceLowest,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AxisColors.borderSubtle, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!compact) ...[
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 11,
                  color: AxisColors.secondary,
                ),
                const SizedBox(width: 5),
                Text(
                  dateStr,
                  style: AxisFonts.spaceGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AxisColors.textHigh,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 1,
                  height: 10,
                  color: AxisColors.borderSubtle,
                ),
                const SizedBox(width: 6),
              ],
              const Icon(
                Icons.schedule_rounded,
                size: 11,
                color: AxisColors.primarySoft,
              ),
              const SizedBox(width: 4),
              Text(
                timeStr,
                style: AxisFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AxisColors.primarySoft,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Interactive PowerSync / network status pill rendered in the desktop titlebar.
class DesktopTitlebarSyncPill extends StatelessWidget {
  const DesktopTitlebarSyncPill({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AuthService().sessionExpiredNotifier,
      builder: (context, isExpired, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: AuthService().authStateNotifier,
          builder: (context, isAuthState, _) {
            return ValueListenableBuilder<bool>(
              valueListenable: NetworkService().isOnlineNotifier,
              builder: (context, isOnline, _) {
                return StreamBuilder<SyncStatus>(
                  stream: isDatabaseInitialized
                      ? db.statusStream
                      : const Stream<SyncStatus>.empty(),
                  initialData: isDatabaseInitialized ? db.currentStatus : null,
                  builder: (context, snapshot) {
                    final syncStatus = snapshot.data;
                    final hasDb = isDatabaseInitialized;
                    final isDbConnected =
                        syncStatus?.connected ?? (hasDb && db.connected);
                    final isDbConnecting = syncStatus?.connecting ?? false;
                    final hasSyncError = syncStatus?.anyError != null;
                    final isAuth = isAuthState || AuthService().isAuthenticated;

                    if (!Platform.environment.containsKey('FLUTTER_TEST') &&
                        isOnline &&
                        hasDb &&
                        isAuth &&
                        !isExpired &&
                        !isDbConnected &&
                        !isDbConnecting &&
                        !hasSyncError) {
                      unawaited(ensurePowerSyncConnected());
                    }

                    final String label;
                    final Color chipColor;
                    if (!isOnline) {
                      label = 'OFFLINE';
                      chipColor = AxisColors.warning;
                    } else if (isExpired) {
                      label = 'EXPIRED';
                      chipColor = AxisColors.error;
                    } else if (!hasDb || !isAuth) {
                      label = 'ONLINE';
                      chipColor = AxisColors.tertiary;
                    } else if (hasSyncError) {
                      label = 'SYNC ERR';
                      chipColor = AxisColors.error;
                    } else if (isDbConnected) {
                      label = 'SYNCED';
                      chipColor = AxisColors.tertiary;
                    } else if (isDbConnecting) {
                      label = 'SYNCING';
                      chipColor = AxisColors.secondary;
                    } else {
                      label = 'LOCAL';
                      chipColor = AxisColors.warning;
                    }

                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          if (isOnline && isExpired) {
                            final router = GoRouter.maybeOf(context);
                            AuthService()
                                .trySilentReAuthWithSavedCredentials()
                                .then((ok) {
                              if (ok) {
                                ensurePowerSyncConnected(forceReconnect: true);
                              } else {
                                router?.go('/auth');
                              }
                            });
                            return;
                          }
                          unawaited(
                            ensurePowerSyncConnected(forceReconnect: true),
                          );
                          unawaited(FriendRepository().syncAllFriendData());
                        },
                        child: TelemetryChip(
                          label: label,
                          dotColor: chipColor,
                          color: chipColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

/// Center search / command omnibar trigger pill.
class DesktopTitlebarOmnibarTrigger extends StatelessWidget {
  const DesktopTitlebarOmnibarTrigger({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AxisColors.surfaceLowest,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AxisColors.borderSubtle, width: 1),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                size: 14,
                color: AxisColors.textDim,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  LocaleService().isArabic
                      ? 'ابحث في المهام، المشاريع، العادات، أو اكتب أمراً...'
                      : 'Search tasks, projects, habits, telemetry, or enter command...',
                  overflow: TextOverflow.ellipsis,
                  style: AxisFonts.getFont(
                    'Geist',
                    fontSize: 11,
                    color: AxisColors.textDim,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AxisColors.surfaceHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AxisColors.borderSubtle, width: 1),
                ),
                child: Text(
                  'Ctrl + K',
                  style: AxisFonts.spaceGrotesk(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: AxisColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
