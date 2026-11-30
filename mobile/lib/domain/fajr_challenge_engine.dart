import 'dart:math';

/// Immutable friendly mental warm-up problem for the Fajr Wake-Up Check.
class FajrMathProblem {
  const FajrMathProblem({
    required this.roundIndex,
    required this.expression,
    required this.expectedAnswer,
    required this.timeLimitSeconds,
  });

  final int roundIndex;
  final String expression;
  final int expectedAnswer;
  final int timeLimitSeconds;
}

/// Pure domain engine driving the gentle single-step Fajr wake-up check.
///
/// Design:
/// - 1 approachable mental arithmetic question (simple addition or subtraction)
///   so the user wakes up cleanly without harsh timers, multi-round resets,
///   or mandatory hold gauntlets.
class FajrChallengeEngine {
  FajrChallengeEngine({Random? random}) : _random = random ?? Random();

  static const int totalMathRounds = 1;
  static const int totalStages = 1;

  final Random _random;

  FajrMathProblem generateProblem({
    int roundIndex = 0,
    int? overrideTimeLimitSeconds,
  }) {
    final useAddition = _random.nextBool();
    if (useAddition) {
      final a = 6 + _random.nextInt(13); // 6..18
      final b = 3 + _random.nextInt(10); // 3..12
      return FajrMathProblem(
        roundIndex: roundIndex,
        expression: '$a + $b = ?',
        expectedAnswer: a + b,
        timeLimitSeconds: overrideTimeLimitSeconds ?? 0,
      );
    }
    final a = 12 + _random.nextInt(13); // 12..24
    final b = 3 + _random.nextInt(8); // 3..10
    return FajrMathProblem(
      roundIndex: roundIndex,
      expression: '$a - $b = ?',
      expectedAnswer: a - b,
      timeLimitSeconds: overrideTimeLimitSeconds ?? 0,
    );
  }

  /// Validates a user-entered string against [problem].
  bool isAnswerCorrect(FajrMathProblem problem, String rawInput) {
    final parsed = int.tryParse(rawInput.trim());
    return parsed != null && parsed == problem.expectedAnswer;
  }
}
