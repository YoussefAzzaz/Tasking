import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/typography.dart';
import 'package:axis/domain/fajr_challenge_engine.dart';
import 'package:axis/ui/habits/widgets/fajr_challenge_widgets.dart';
import 'package:axis/ui/habits/widgets/fajr_math_prompt_card.dart';

/// Non-dismissible, intense 4-stage Fajr wake-up protocol:
/// 3 timed escalating arithmetic rounds + a sustained 4-second physical hold
/// with zero one-tap bypasses so users cannot turn off the alarm half-asleep.
class FajrAlarmDialog extends StatefulWidget {
  const FajrAlarmDialog({
    super.key,
    required this.onAlarmDismissed,
    this.random,
    this.holdDuration = const Duration(seconds: 4),
    this.roundTimeLimitSeconds,
    this.showFollowupNotice = true,
  });

  final VoidCallback onAlarmDismissed;
  final Random? random;
  final Duration holdDuration;
  final int? roundTimeLimitSeconds;
  final bool showFollowupNotice;

  @override
  State<FajrAlarmDialog> createState() => _FajrAlarmDialogState();
}

class _FajrAlarmDialogState extends State<FajrAlarmDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final FajrChallengeEngine _engine;

  int _currentRound = 0;
  int _consecutiveErrors = 0;
  late FajrMathProblem _problem;
  int _secondsLeft = 25;
  Timer? _roundTimer;

  bool _inHoldStage = false;
  bool _isHolding = false;
  double _holdProgress = 0.0;
  Timer? _holdTimer;

  String _userAnswer = '';
  String? _errorMessage;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _engine = FajrChallengeEngine(random: widget.random);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _loadRound(0);
  }

  void _loadRound(int roundIndex) {
    _roundTimer?.cancel();
    _currentRound = roundIndex;
    _problem = _engine.generateProblem(
      roundIndex: roundIndex,
      overrideTimeLimitSeconds: widget.roundTimeLimitSeconds,
    );
    _secondsLeft = _problem.timeLimitSeconds;
    _userAnswer = '';
    _startRoundCountdown();
  }

  void _startRoundCountdown() {
    _roundTimer?.cancel();
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _inHoldStage || _isSuccess) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        HapticFeedback.heavyImpact();
        setState(() {
          _errorMessage = context.isArabic
              ? 'انتهى الوقت! تم توليد مسألة جديدة — استيقظ وحلها!'
              : 'Time expired! Fresh problem generated — stay awake!';
          _loadRound(_currentRound);
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _roundTimer?.cancel();
    _holdTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _onDigitPressed(String digit) {
    if (_isSuccess || _inHoldStage || _userAnswer.length >= 4) return;
    HapticFeedback.lightImpact();
    setState(() {
      _userAnswer += digit;
      _errorMessage = null;
    });
  }

  void _onClearPressed() {
    if (_isSuccess || _inHoldStage) return;
    HapticFeedback.selectionClick();
    setState(() {
      _userAnswer = '';
      _errorMessage = null;
    });
  }

  void _onSubmit() {
    if (_isSuccess || _inHoldStage) return;
    if (_engine.isAnswerCorrect(_problem, _userAnswer)) {
      HapticFeedback.heavyImpact();
      _consecutiveErrors = 0;
      if (_currentRound + 1 < FajrChallengeEngine.totalMathRounds) {
        setState(() {
          _errorMessage = null;
          _loadRound(_currentRound + 1);
        });
      } else {
        _roundTimer?.cancel();
        setState(() {
          _inHoldStage = true;
          _errorMessage = null;
        });
      }
    } else {
      HapticFeedback.vibrate();
      _consecutiveErrors++;
      final resetAll =
          _consecutiveErrors >= FajrChallengeEngine.maxConsecutiveErrorsBeforeReset;
      final nextRound = resetAll ? 0 : _currentRound;
      if (resetAll) _consecutiveErrors = 0;

      setState(() {
        _errorMessage = resetAll
            ? (context.isArabic
                ? 'خطآن متتاليان! تمت الإعادة للمرحلة ١ — استيقظ تماماً!'
                : '2 misses in a row! Reset to Round 1 — wake up fully!')
            : (context.isArabic
                ? 'إجابة غير صحيحة! مسألة جديدة — ركّز واستيقظ!'
                : 'Incorrect! Fresh problem — focus and wake up!');
        _loadRound(nextRound);
      });
    }
  }

  void _onHoldStart() {
    if (_isSuccess || !_inHoldStage) return;
    HapticFeedback.mediumImpact();
    _holdTimer?.cancel();
    final totalMs = widget.holdDuration.inMilliseconds.clamp(100, 15000);
    const tickMs = 50;
    int elapsedMs = 0;
    setState(() {
      _isHolding = true;
      _holdProgress = 0.0;
      _errorMessage = null;
    });

    _holdTimer = Timer.periodic(const Duration(milliseconds: tickMs), (timer) {
      if (!mounted || !_isHolding) {
        timer.cancel();
        return;
      }
      elapsedMs += tickMs;
      final progress = (elapsedMs / totalMs).clamp(0.0, 1.0);
      if (progress >= 1.0) {
        timer.cancel();
        _completeMission();
      } else {
        setState(() => _holdProgress = progress);
      }
    });
  }

  void _onHoldCancel() {
    if (_isSuccess || !_isHolding) return;
    _holdTimer?.cancel();
    HapticFeedback.lightImpact();
    setState(() {
      _isHolding = false;
      _holdProgress = 0.0;
      _errorMessage = context.isArabic
          ? 'لا ترفع إصبعك! اضغط مطولاً حتى يكتمل الشريط.'
          : 'Released too early! Keep holding until the bar fills.';
    });
  }

  void _completeMission() {
    HapticFeedback.heavyImpact();
    setState(() {
      _isHolding = false;
      _holdProgress = 1.0;
      _isSuccess = true;
      _errorMessage = null;
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      widget.onAlarmDismissed();
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    final activeStage = _isSuccess
        ? FajrChallengeEngine.totalStages
        : (_inHoldStage ? FajrChallengeEngine.totalMathRounds : _currentRound);

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Container(
          decoration: BoxDecoration(
            color: AxisColors.surfaceLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isSuccess ? AxisColors.success : AxisColors.danger,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (_isSuccess ? AxisColors.success : AxisColors.danger)
                    .withValues(alpha: 0.35),
                blurRadius: 28,
                spreadRadius: 3,
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(isAr),
                const SizedBox(height: 10),
                FajrStageProgressBar(
                  activeStage: activeStage,
                  isSuccess: _isSuccess,
                ),
                const SizedBox(height: 12),
                if (_isSuccess)
                  FajrSuccessPanel(
                    isArabic: isAr,
                    showFollowupNotice: widget.showFollowupNotice,
                  )
                else if (_inHoldStage)
                  FajrAwakeHoldStage(
                    isArabic: isAr,
                    holdDurationSeconds: widget.holdDuration.inSeconds,
                    isHolding: _isHolding,
                    holdProgress: _holdProgress,
                    onHoldStart: _onHoldStart,
                    onHoldCancel: _onHoldCancel,
                  )
                else
                  _buildMathStage(isAr),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: AxisFonts.getFont(
                      'Geist',
                      fontSize: 11,
                      color: AxisColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isAr) {
    final accent = _isSuccess ? AxisColors.success : AxisColors.danger;
    return Column(
      children: [
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, _) => Transform.scale(
            scale: 1.0 + (_pulseController.value * 0.1),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: accent, width: 1.5),
              ),
              child: Icon(
                _isSuccess ? Icons.check_circle_rounded : Icons.alarm_on_rounded,
                size: 26,
                color: accent,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isSuccess
              ? (isAr ? 'مستيقظ ومستعد لصلاة الفجر' : 'AWAKE AND READY')
              : (isAr ? 'مهمة الاستيقاظ لصلاة الفجر' : 'FAJR WAKE-UP MISSION'),
          textAlign: TextAlign.center,
          style: AxisFonts.spaceGrotesk(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: _isSuccess ? AxisColors.success : AxisColors.textHigh,
            letterSpacing: isAr ? 0 : 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          isAr ? 'الصلاة خير من النوم' : 'Prayer is better than sleep',
          style: AxisFonts.getFont('Geist', fontSize: 11, color: AxisColors.secondary),
        ),
      ],
    );
  }

  Widget _buildMathStage(bool isAr) {
    return Column(
      children: [
        FajrMathPromptCard(
          isArabic: isAr,
          roundIndex: _currentRound,
          secondsLeft: _secondsLeft,
          timeLimitSeconds: _problem.timeLimitSeconds,
          expression: _problem.expression,
          userAnswer: _userAnswer,
          hasError: _errorMessage != null,
        ),
        const SizedBox(height: 12),
        FajrMathNumpad(
          isArabic: isAr,
          disabled: _isSuccess,
          onDigit: _onDigitPressed,
          onClear: _onClearPressed,
          onSubmit: _onSubmit,
        ),
      ],
    );
  }
}
