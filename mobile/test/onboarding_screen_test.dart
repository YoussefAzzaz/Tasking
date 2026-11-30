import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/locale_service.dart';
import 'package:axis/core/storage/axis_storage.dart';
import 'package:axis/data/onboarding/onboarding_service.dart';
import 'package:axis/domain/onboarding_flow.dart';
import 'package:axis/ui/onboarding/onboarding_screen.dart';
import 'package:axis/ui/onboarding/widgets/app_tour_card.dart';

void main() {
  late Directory tmp;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('axis_onboarding_widget_');
    AxisStorage.resetForTesting();
    AxisStorage.debugOverrideRootPath = tmp.path;
    OnboardingService().debugSetStatus(OnboardingStatus.pending);
    LocaleService().localeNotifier.value = const Locale('en');
  });

  tearDown(() {
    AxisStorage.resetForTesting();
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  Future<GoRouter> pumpTour(
    WidgetTester tester, {
    Locale? locale,
    Size size = const Size(375, 812),
    String initial = '/onboarding',
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    if (locale != null) {
      LocaleService().localeNotifier.value = locale;
    }

    final router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/today',
          builder: (_, _) => const Scaffold(body: Center(child: AppTourCard())),
        ),
        GoRoute(
          path: '/habits',
          builder: (_, _) => const Scaffold(body: Text('HABITS_HOME')),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (_, state) => OnboardingScreen(
            replay: state.uri.queryParameters['replay'] == '1',
            returnPath: state.uri.queryParameters['from'],
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: LocaleService().localeNotifier,
        builder: (context, activeLocale, _) => MaterialApp.router(
          routerConfig: router,
          locale: activeLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
    await tester.pumpAndSettle();
  }

  /// Triggers [action] inside the real async zone so `OnboardingService.record`
  /// completes its disk write, then settles animations and returns the file text.
  Future<String> finishAndReadState(
    WidgetTester tester,
    Future<void> Function() action,
  ) async {
    await tester.runAsync(() async {
      await action();
      final file = await AxisStorage.getOnboardingStateFile();
      for (var i = 0; i < 40 && !await file.exists(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    late String contents;
    await tester.runAsync(() async {
      final file = await AxisStorage.getOnboardingStateFile();
      expect(await file.exists(), isTrue);
      contents = await file.readAsString();
    });
    return contents;
  }

  testWidgets('walks every step, then completes and records once', (tester) async {
    await pumpTour(tester);
    final total = OnboardingProgress.total;
    expect(find.text('Step 1 of $total'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.byKey(const ValueKey('onboarding_back_button')), findsNothing);

    for (var i = 2; i <= total; i++) {
      await tapNext(tester);
      expect(find.text('Step $i of $total'), findsOneWidget);
    }
    expect(find.text('Start using AXIS'), findsOneWidget);

    final json = await finishAndReadState(
      tester,
      () => tester.tap(find.byKey(const ValueKey('onboarding_next_button'))),
    );
    expect(find.byType(AppTourCard), findsOneWidget);
    expect(OnboardingService().status, OnboardingStatus.finished);
    expect(json, contains('"outcome":"completed"'));
  });

  testWidgets('skip leaves immediately, records skipped, and never reappears', (tester) async {
    final router = await pumpTour(tester);
    final json = await finishAndReadState(
      tester,
      () => tester.tap(find.byKey(const ValueKey('onboarding_skip_button'))),
    );

    expect(find.byType(AppTourCard), findsOneWidget);
    expect(OnboardingService().status, OnboardingStatus.finished);
    expect(json, contains('"outcome":"skipped"'));

    // Once finished, even an explicit navigation back to /onboarding bounces home.
    expect(
      resolveOnboardingRedirect(
        matchedLocation: '/onboarding',
        uri: Uri.parse('/onboarding'),
        hasSession: true,
        status: OnboardingService().status,
        resolveHome: () => '/today',
      ),
      '/today',
    );
    expect(router.state.uri.path, '/today');
  });

  testWidgets('returns to the interrupted destination (home screen widget deep link)', (tester) async {
    await pumpTour(tester, initial: '/onboarding?from=%2Fhabits');
    await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
    await tester.pumpAndSettle();
    expect(find.text('HABITS_HOME'), findsOneWidget);
  });

  testWidgets('home screen widgets step lists all three widgets and how to add them', (tester) async {
    await pumpTour(tester);
    final widgetsIndex = OnboardingStep.widgets.index;
    for (var i = 0; i < widgetsIndex; i++) {
      await tapNext(tester);
    }
    expect(find.text('HOME SCREEN WIDGETS'), findsOneWidget);
    expect(find.text('Today Tasks'), findsWidgets);
    expect(find.text('Prayer Times'), findsWidgets);
    expect(find.text('Habit Streaks'), findsWidgets);
    expect(find.textContaining('How to add:'), findsOneWidget);
  });

  testWidgets('replay from AppTourCard opens tour and closes without recording state', (tester) async {
    OnboardingService().debugSetStatus(OnboardingStatus.finished);
    await pumpTour(tester, initial: '/today');

    await tester.tap(find.byKey(const ValueKey('app_tour_replay_card')));
    await tester.pumpAndSettle();

    expect(find.text('Close'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
    await tester.pumpAndSettle();

    expect(find.byType(AppTourCard), findsOneWidget);
    final exists = await tester.runAsync(() async {
      final file = await AxisStorage.getOnboardingStateFile();
      return file.exists();
    });
    expect(exists, isFalse, reason: 'replays must not write state');
  });

  testWidgets('language picker switches between English and Arabic RTL live', (tester) async {
    await pumpTour(tester, locale: const Locale('en'));
    final total = OnboardingProgress.total;
    expect(find.text('Step 1 of $total'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('onboarding_language_ar')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.text('الخطوة 1 من $total'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(OnboardingScreen))),
      TextDirection.rtl,
    );
  });

  testWidgets('Arabic renders RTL with localized controls and no overflow', (tester) async {
    await pumpTour(tester, locale: const Locale('ar'));
    expect(find.text('تخطي'), findsOneWidget);
    expect(find.text('الخطوة 1 من ${OnboardingProgress.total}'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.byType(OnboardingScreen)));
    expect(dir, TextDirection.rtl);
    for (var i = 0; i < OnboardingProgress.total; i++) {
      expect(tester.takeException(), isNull, reason: 'step $i');
      if (i < OnboardingProgress.total - 1) await tapNext(tester);
    }
    expect(find.text('ابدأ استخدام AXIS'), findsOneWidget);
  });

  for (final size in const [Size(375, 667), Size(1280, 800)]) {
    testWidgets('every step lays out without overflow at ${size.width.toInt()}px', (tester) async {
      await pumpTour(tester, size: size);
      for (var i = 0; i < OnboardingProgress.total; i++) {
        expect(tester.takeException(), isNull, reason: 'step $i at $size');
        if (i < OnboardingProgress.total - 1) await tapNext(tester);
      }
    });
  }

  testWidgets('keyboard arrows and Escape work on desktop', (tester) async {
    await pumpTour(tester, size: const Size(1280, 800));
    final total = OnboardingProgress.total;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of $total'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of $total'), findsOneWidget);

    final json = await finishAndReadState(
      tester,
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    );
    expect(find.byType(AppTourCard), findsOneWidget);
    expect(json, contains('"outcome":"skipped"'));
  });
}
