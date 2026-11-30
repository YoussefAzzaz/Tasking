import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/storage/axis_storage.dart';
import 'package:axis/data/onboarding/onboarding_service.dart';
import 'package:axis/domain/onboarding_flow.dart';
import 'package:axis/ui/onboarding/onboarding_step_style.dart';
import 'package:flutter/material.dart';

void main() {
  group('Onboarding content parity', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      test('${locale.languageCode} copy and styles cover every step', () {
        final pages = AppLocalizations(locale).onboardingPages;
        expect(pages.length, OnboardingStep.values.length);
        for (final step in OnboardingStep.values) {
          final copy = pages[step.index];
          final style = onboardingStyleFor(step);
          expect(copy.title.trim(), isNotEmpty, reason: '$step title');
          expect(copy.summary.trim(), isNotEmpty, reason: '$step summary');
          expect(copy.points, isNotEmpty, reason: '$step points');
          expect(style.pointIcons.length, copy.points.length,
              reason: '$step needs one icon per point');
        }
      });
    }

    test('English and Arabic have the same number of points per step', () {
      final en = AppLocalizations(const Locale('en')).onboardingPages;
      final ar = AppLocalizations(const Locale('ar')).onboardingPages;
      for (var i = 0; i < en.length; i++) {
        expect(ar[i].points.length, en[i].points.length,
            reason: '${OnboardingStep.values[i]} point count');
      }
    });

    test('the tour explains every product area including home screen widgets', () {
      final text = AppLocalizations(const Locale('en'))
          .onboardingPages
          .expand((p) => [p.title, p.summary, ...p.points.map((x) => '${x.title} ${x.body}')])
          .join(' ')
          .toLowerCase();
      for (final keyword in const [
        'task', 'calendar', 'prayer', 'adhan', 'qibla', 'habit', 'focus',
        'notes', 'journal', 'companion', 'widget', 'sync', 'windows',
      ]) {
        expect(text, contains(keyword), reason: 'missing coverage of "$keyword"');
      }
    });
  });

  group('OnboardingProgress', () {
    test('navigates and clamps at both ends', () {
      const first = OnboardingProgress();
      expect(first.isFirst, isTrue);
      expect(first.previous, first);
      var p = first;
      for (var i = 0; i < OnboardingProgress.total + 3; i++) {
        p = p.next;
      }
      expect(p.isLast, isTrue);
      expect(p.next, p);
      expect(p.fraction, 1.0);
      expect(OnboardingProgress.clamped(-4).index, 0);
      expect(OnboardingProgress.clamped(999).isLast, isTrue);
    });
  });

  group('resolveOnboardingRedirect', () {
    String? run(String location, {bool session = true, OnboardingStatus status = OnboardingStatus.pending}) {
      return resolveOnboardingRedirect(
        matchedLocation: Uri.parse(location).path,
        uri: Uri.parse(location),
        hasSession: session,
        status: status,
        resolveHome: () => '/today',
      );
    }

    test('sends a pending signed-in user to the tour, remembering the target', () {
      expect(run('/today'), '/onboarding?from=%2Ftoday');
      expect(run('/habits'), '/onboarding?from=%2Fhabits');
    });

    test('never interrupts splash, auth, or signed-out users', () {
      expect(run('/splash'), isNull);
      expect(run('/auth'), isNull);
      expect(run('/today', session: false), isNull);
      expect(run('/onboarding', session: false), isNull);
    });

    test('does nothing once finished or while state is unknown', () {
      expect(run('/today', status: OnboardingStatus.finished), isNull);
      expect(run('/today', status: OnboardingStatus.unknown), isNull);
    });

    test('keeps pending users on the tour and lets replay through', () {
      expect(run('/onboarding'), isNull);
      expect(run('/onboarding?replay=1', status: OnboardingStatus.finished), isNull);
    });

    test('returns finished users from /onboarding to their target or home', () {
      expect(run('/onboarding?from=%2Fhabits', status: OnboardingStatus.finished), '/habits');
      expect(run('/onboarding', status: OnboardingStatus.finished), '/today');
    });

    test('rejects unsafe return paths', () {
      expect(sanitizeOnboardingReturnPath('//evil.example'), isNull);
      expect(sanitizeOnboardingReturnPath('https://evil.example'), isNull);
      expect(sanitizeOnboardingReturnPath('/onboarding'), isNull);
      expect(sanitizeOnboardingReturnPath('/auth'), isNull);
      expect(sanitizeOnboardingReturnPath(null), isNull);
      expect(sanitizeOnboardingReturnPath('/habits'), '/habits');
    });
  });

  group('OnboardingService persistence', () {
    late Directory tmp;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('axis_onboarding_test_');
      AxisStorage.resetForTesting();
      AxisStorage.debugOverrideRootPath = tmp.path;
      OnboardingService().debugSetStatus(OnboardingStatus.unknown);
    });

    tearDown(() {
      AxisStorage.resetForTesting();
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    test('existing users with no state file get the tour once', () async {
      await OnboardingService().init();
      expect(OnboardingService().status, OnboardingStatus.pending);
    });

    test('completing or skipping is persisted and survives a restart', () async {
      for (final outcome in OnboardingOutcome.values) {
        OnboardingService().debugSetStatus(OnboardingStatus.pending);
        await OnboardingService().record(outcome);
        expect(OnboardingService().status, OnboardingStatus.finished);

        // Simulate a cold start.
        OnboardingService().debugSetStatus(OnboardingStatus.unknown);
        await OnboardingService().init();
        expect(OnboardingService().status, OnboardingStatus.finished,
            reason: '${outcome.name} must not show the tour again');
      }
    });

    test('record flips status before persistence completes', () {
      OnboardingService().debugSetStatus(OnboardingStatus.pending);
      final future = OnboardingService().record(OnboardingOutcome.skipped);
      expect(OnboardingService().status, OnboardingStatus.finished);
      return future;
    });

    test('stored file contains outcome, version and UTC timestamp', () async {
      await OnboardingService().record(OnboardingOutcome.completed);
      final file = await AxisStorage.getOnboardingStateFile();
      final map = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      expect(map['outcome'], 'completed');
      expect(map['version'], OnboardingService.currentVersion);
      expect((map['recorded_at'] as String).endsWith('Z'), isTrue);
    });

    test('corrupt, unrecorded or older-version state shows the tour again', () {
      expect(OnboardingService.parseForTesting('not json'), OnboardingStatus.pending);
      expect(OnboardingService.parseForTesting('[]'), OnboardingStatus.pending);
      expect(OnboardingService.parseForTesting('{}'), OnboardingStatus.pending);
      expect(
        OnboardingService.parseForTesting('{"version":0,"outcome":"completed"}'),
        OnboardingStatus.pending,
      );
      expect(
        OnboardingService.parseForTesting('{"version":1,"outcome":"skipped"}'),
        OnboardingStatus.finished,
      );
    });
  });
}
