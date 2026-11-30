import 'dart:math';

/// Immutable mental-arithmetic stage in the multi-step Fajr Wake-Up Protocol.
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

/// Pure domain engine driving the escalated multi-stage Fajr wake-up challenge.
///
/// Escalation rules:
/// - Round 1: `(A x B) + C` mental multiplication + addition (25s limit)
/// - Round 2: `(A x B) - C` mental multiplication + subtraction (25s limit)
/// - Round 3: `A + B - C` 3-term two-digit arithmetic (30s limit)
/// - Final stage: sustained 4-second physical hold confirmation (handled by UI)
/// - Wrong answer regenerates the current round; 2 consecutive misses reset back to Round 1.
class FajrChallengeEngine {
  FajrChallengeEngine({Random? random}) : _random = random ?? Random();

  static const int totalMathRounds = 3;
  static const int totalStages = totalMathRounds + 1; // 3 math rounds + 1 hold stage
  static const int maxConsecutiveErrorsBeforeReset = 2;

  final Random _random;

  FajrMathProblem generateProblem({
    required int roundIndex,
    int? overrideTimeLimitSeconds,
  }) {
    final stage = roundIndex.clamp(0, totalMathRounds - 1);
    switch (stage) {
      case 0:
        final a = 6 + _random.nextInt(7); // 6..12
        final b = 4 + _random.nextInt(6); // 4..9
        final c = 11 + _random.nextInt(25); // 11..35
        return FajrMathProblem(
          roundIndex: 0,
          expression: '($a × $b) + $c = ?',
          expectedAnswer: (a * b) + c,
          timeLimitSeconds: overrideTimeLimitSeconds ?? 25,
        );
      case 1:
        final a = 7 + _random.nextInt(7); // 7..13
        final b = 5 + _random.nextInt(5); // 5..9
        final c = 12 + _random.nextInt(18); // 12..29
        return FajrMathProblem(
          roundIndex: 1,
          expression: '($a × $b) - $c = ?',
          expectedAnswer: (a * b) - c,
          timeLimitSeconds: overrideTimeLimitSeconds ?? 25,
        );
      default:
        final a = 35 + _random.nextInt(55); // 35..89
        final b = 24 + _random.nextInt(45); // 24..68
        final c = 15 + _random.nextInt(28); // 15..42
        return FajrMathProblem(
          roundIndex: 2,
          expression: '$a + $b - $c = ?',
          expectedAnswer: a + b - c,
          timeLimitSeconds: overrideTimeLimitSeconds ?? 30,
        );
    }
  }

  /// Validates a user-entered string against [problem].
  bool isAnswerCorrect(FajrMathProblem problem, String rawInput) {
    final parsed = int.tryParse(rawInput.trim());
    return parsed != null && parsed == problem.expectedAnswer;
  }
}
