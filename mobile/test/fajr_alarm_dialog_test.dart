import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:axis/domain/fajr_challenge_engine.dart';
import 'package:axis/ui/habits/widgets/fajr_alarm_dialog.dart';

void main() {
  Future<void> enterDigitsAndSubmit(WidgetTester tester, String digits) async {
    for (final ch in digits.split('')) {
      final key = ValueKey('numpad_$ch');
      await tester.ensureVisible(find.byKey(key));
      await tester.tap(find.byKey(key));
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(const ValueKey('numpad_OK')));
    await tester.tap(find.byKey(const ValueKey('numpad_OK')));
    await tester.pump();
  }

  testWidgets(
      'FajrAlarmDialog enforces 3 arithmetic rounds plus hold confirmation with no bypass',
      (tester) async {
    bool dismissed = false;
    final seededEngine = FajrChallengeEngine(random: Random(42));
    final r0 = seededEngine.generateProblem(roundIndex: 0);
    final r1 = seededEngine.generateProblem(roundIndex: 1);
    final r2 = seededEngine.generateProblem(roundIndex: 2);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FajrAlarmDialog(
            random: Random(42),
            holdDuration: const Duration(milliseconds: 200),
            onAlarmDismissed: () => dismissed = true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('FAJR WAKE-UP MISSION'), findsOneWidget);
    expect(find.text('ROUND 1 OF 3'), findsOneWidget);
    expect(find.text(r0.expression), findsOneWidget);
    // No 1-tap Stop Alarm bypass button exists
    expect(find.byKey(const ValueKey('stop_fajr_alarm_button')), findsNothing);

    // Solve Round 1
    await enterDigitsAndSubmit(tester, '${r0.expectedAnswer}');
    expect(find.text('ROUND 2 OF 3'), findsOneWidget);
    expect(find.text(r1.expression), findsOneWidget);
    expect(dismissed, isFalse);

    // Solve Round 2
    await enterDigitsAndSubmit(tester, '${r1.expectedAnswer}');
    expect(find.text('ROUND 3 OF 3'), findsOneWidget);
    expect(find.text(r2.expression), findsOneWidget);
    expect(dismissed, isFalse);

    // Solve Round 3 -> transitions to Final Hold stage
    await enterDigitsAndSubmit(tester, '${r2.expectedAnswer}');
    expect(find.byKey(const ValueKey('fajr_awake_hold_button')), findsOneWidget);
    expect(dismissed, isFalse);

    // Releasing too early must NOT dismiss
    final holdFinder = find.byKey(const ValueKey('fajr_awake_hold_button'));
    final gestureShort = await tester.startGesture(tester.getCenter(holdFinder));
    await tester.pump(const Duration(milliseconds: 60));
    await gestureShort.up();
    await tester.pump();
    expect(find.textContaining('Released too early'), findsOneWidget);
    expect(dismissed, isFalse);

    // Holding continuously for full duration completes mission
    final gestureFull = await tester.startGesture(tester.getCenter(holdFinder));
    await tester.pump(const Duration(milliseconds: 300));
    await gestureFull.up();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(dismissed, isTrue);
  });

  testWidgets('FajrAlarmDialog resets to Round 1 after 2 consecutive wrong answers',
      (tester) async {
    final seededEngine = FajrChallengeEngine(random: Random(7));
    final r0 = seededEngine.generateProblem(roundIndex: 0);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FajrAlarmDialog(
            random: Random(7),
            onAlarmDismissed: () {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Advance to Round 2
    await enterDigitsAndSubmit(tester, '${r0.expectedAnswer}');
    expect(find.text('ROUND 2 OF 3'), findsOneWidget);

    // Miss #1 on Round 2 stays on Round 2 with a fresh problem
    await enterDigitsAndSubmit(tester, '9999');
    expect(find.text('ROUND 2 OF 3'), findsOneWidget);
    expect(find.textContaining('Incorrect!'), findsOneWidget);

    // Miss #2 resets back to Round 1
    await enterDigitsAndSubmit(tester, '9999');
    expect(find.text('ROUND 1 OF 3'), findsOneWidget);
    expect(find.textContaining('2 misses in a row'), findsOneWidget);
  });
}
