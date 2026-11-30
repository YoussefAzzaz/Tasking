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
      'FajrAlarmDialog completes cleanly after 1 gentle arithmetic question',
      (tester) async {
    bool dismissed = false;
    final seededEngine = FajrChallengeEngine(random: Random(42));
    final problem = seededEngine.generateProblem();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FajrAlarmDialog(
            random: Random(42),
            onAlarmDismissed: () => dismissed = true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('FAJR WAKE-UP CHECK'), findsOneWidget);
    expect(find.text(problem.expression), findsOneWidget);

    // Wrong answer clears input gently without resetting/regenerating the problem
    await enterDigitsAndSubmit(tester, '9999');
    expect(find.text('Not quite — try again'), findsOneWidget);
    expect(find.text(problem.expression), findsOneWidget);
    expect(dismissed, isFalse);

    // Correct answer stops the alarm after brief confirmation
    await enterDigitsAndSubmit(tester, '${problem.expectedAnswer}');
    expect(find.text('Good morning! Fajr alarm stopped.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(dismissed, isTrue);
  });

  testWidgets('FajrAlarmDialog offers Snooze 5 min for breathing room',
      (tester) async {
    bool snoozed = false;
    bool dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FajrAlarmDialog(
            random: Random(7),
            onAlarmDismissed: () => dismissed = true,
            onSnooze: () => snoozed = true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final snoozeBtn = find.byKey(const ValueKey('fajr_dialog_snooze_button'));
    expect(snoozeBtn, findsOneWidget);
    await tester.ensureVisible(snoozeBtn);
    await tester.tap(snoozeBtn);
    await tester.pump();

    expect(snoozed, isTrue);
    expect(dismissed, isFalse);
  });
}
