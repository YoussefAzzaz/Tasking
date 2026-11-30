import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:axis/ui/tasks/tasks_screen.dart';
import 'package:axis/ui/today/today_screen.dart';
import 'package:axis/ui/habits/habits_screen.dart';
import 'package:axis/ui/notes/notes_screen.dart';
import 'package:axis/ui/me/me_screen.dart';
import 'package:axis/ui/focus/focus_screen.dart';
import 'package:axis/ui/friends/friends_screen.dart';
import 'package:axis/ui/common/splash_screen.dart';
import 'package:axis/ui/auth/auth_screen.dart';
import 'package:axis/ui/calendar/calendar_screen.dart';
import 'package:axis/ui/debug/adhan_alarm_debug_screen.dart';
import 'package:axis/data/auth_service.dart';
import 'package:axis/core/widget_navigation_service.dart';
import 'package:axis/ui/shell/app_shell.dart';
import 'package:axis/data/onboarding/onboarding_service.dart';
import 'package:axis/domain/onboarding_flow.dart';
import 'package:axis/ui/onboarding/onboarding_screen.dart';

export 'package:axis/ui/shell/app_shell.dart';
export 'package:axis/ui/shell/floating_focus_session_bar.dart';

/// Global navigator key for presenting system-wide dialogs and alarms
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Computes the initial route, skipping splash animation when opened from a home screen widget.
String _computeInitialLocation() {
  final widgetNav = WidgetNavigationService();
  if (widgetNav.launchedFromWidget && AuthService().hasActiveSession) {
    return widgetNav.resolveInitialAuthenticatedRoute();
  }
  return '/splash';
}

/// GoRouter configuration with IndexedStack state persistence
final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: _computeInitialLocation(),
  // Root cause: the tour decision lives outside AuthService, so finishing or skipping
  // it must also re-run redirects or the router would keep showing /onboarding.
  refreshListenable: Listenable.merge([
    AuthService().authStateNotifier,
    OnboardingService().statusNotifier,
  ]),
  onException: (context, state, routerInstance) {
    final hasSession = AuthService().hasActiveSession;
    final widgetRoute = WidgetNavigationService.routeFromUri(state.uri);
    routerInstance.go(hasSession ? (widgetRoute ?? '/today') : '/auth');
  },
  redirect: (context, state) {
    final auth = AuthService();
    final isAuthenticated = auth.isAuthenticated;
    final hasSession = auth.hasActiveSession;
    final isAuthRoute = state.matchedLocation == '/auth';
    final isSplashRoute = state.matchedLocation == '/splash';

    if (isSplashRoute) return null;

    if (!hasSession && !isAuthRoute) {
      return '/auth';
    }
    if (hasSession && state.matchedLocation == '/prayers') {
      return '/today';
    }
    // Only redirect away from /auth if the user has an actual authenticated cloud account
    // whose session is NOT expired. Local guests and users with expired tokens MUST be
    // allowed to open /auth to re-authenticate, switch accounts, or sign in!
    if (isAuthenticated && !auth.isSessionExpired && isAuthRoute) {
      return WidgetNavigationService().resolveInitialAuthenticatedRoute();
    }
    // First-run product tour: once per installation, for new and existing users.
    // Runs last so auth and splash rules always win and Adhan alarms (which are
    // pushed on the root navigator) are never blocked by it.
    return resolveOnboardingRedirect(
      matchedLocation: state.matchedLocation,
      uri: state.uri,
      hasSession: hasSession,
      status: OnboardingService().status,
      resolveHome: WidgetNavigationService().resolveInitialAuthenticatedRoute,
    );
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/auth',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => OnboardingScreen(
        replay: state.uri.queryParameters['replay'] == '1',
        returnPath: state.uri.queryParameters['from'],
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tasks',
              builder: (context, state) => const TasksScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/habits',
              builder: (context, state) => const HabitsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/today',
              builder: (context, state) => const TodayScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/notes',
              builder: (context, state) => const NotesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/friends',
              builder: (context, state) => const FriendsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarScreen(),
    ),
    GoRoute(
      path: '/me',
      builder: (context, state) => const MeScreen(),
    ),
    GoRoute(
      path: '/focus',
      builder: (context, state) => const FocusScreen(),
    ),
    GoRoute(
      path: '/badges',
      builder: (context, state) => const MasteryBadgesScreen(),
    ),
    if (kDebugMode)
      GoRoute(
        path: '/debug/adhan-alarm',
        builder: (context, state) => const AdhanAlarmDebugScreen(),
      ),
    GoRoute(
      path: '/prayers',
      redirect: (context, state) => AuthService().hasActiveSession ? '/today' : '/auth',
    ),
  ],
);
