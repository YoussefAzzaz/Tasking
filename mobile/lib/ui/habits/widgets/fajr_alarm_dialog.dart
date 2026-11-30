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

/// Gentle, single-question Fajr wake-up check dialog.
///
/// Gives the user breathing room:
/// - 1 simple addition/subtraction check (no countdown timer, no reset penalty,
///   no mandatory hold stage).
/// - User can always close back to the Fajr screen or tap Snooze (+5 min).
class FajrAlarmDialog extends StatefulWidget {
  const FajrAlarmDialog({
    super.key,
    required this.onAlarmDismissed,
    this.onSnooze,
    this.random,
  });

  final VoidCallback onAlarmDismissed;
  final VoidCallback? onSnooze;
  final Random? random;

  @override
  State<FajrAlarmDialog> createState() => _FajrAlarmDialogState();
}

class _FajrAlarmDialogState extends State<FajrAlarmDialog> {
  late final FajrChallengeEngine _engine;
  late FajrMathProblem _problem;

  String _userAnswer = '';
  String? _errorMessage;
  bool _isSuccess = false;
  bool _didFinishCallback = false;

  @override
  void initState() {
    super.initState();
    _engine = FajrChallengeEngine(random: widget.random);
    _problem = _engine.generateProblem();
  }

  void _onDigitPressed(String digit) {
    if (_isSuccess || _userAnswer.length >= 4) return;
    HapticFeedback.lightImpact();
    setState(() {
      _userAnswer += digit;
      _errorMessage = null;
    });
  }

  void _onClearPressed() {
    if (_isSuccess) return;
    HapticFeedback.selectionClick();
    setState(() {
      _userAnswer = '';
      _errorMessage = null;
    });
  }

  void _onSubmit() {
    if (_isSuccess) return;
    if (_engine.isAnswerCorrect(_problem, _userAnswer)) {
      HapticFeedback.mediumImpact();
      setState(() {
        _isSuccess = true;
        _errorMessage = null;
      });
      // Root cause: previously called widget.onAlarmDismissed() before popping
      // this dialog, causing _dismiss() to pop FajrAlarmDialog instead of
      // AdhanFullScreenAlarm and leaving the prayer screen stuck on screen.
      // Close this dialog cleanly first, then invoke onAlarmDismissed().
      Future.delayed(const Duration(milliseconds: 450), _finishAndDismiss);
    } else {
      HapticFeedback.lightImpact();
      setState(() {
        _userAnswer = '';
        _errorMessage = context.isArabic
            ? 'إجابة غير مطابقة — حاول مرة أخرى بهدوء'
            : 'Not quite — try again';
      });
    }
  }

  void _finishAndDismiss() {
    if (_didFinishCallback) return;
    _didFinishCallback = true;
    if (mounted) {
      final selfRoute = ModalRoute.of(context);
      final nav = selfRoute?.navigator ?? Navigator.of(context, rootNavigator: true);
      if (selfRoute != null && selfRoute.isActive) {
        if (selfRoute.isCurrent) {
          nav.pop();
        } else {
          nav.removeRoute(selfRoute);
        }
      }
    }
    widget.onAlarmDismissed();
  }

  void _handleSnooze() {
    if (_didFinishCallback) return;
    _didFinishCallback = true;
    HapticFeedback.lightImpact();
    if (mounted) {
      final selfRoute = ModalRoute.of(context);
      final nav = selfRoute?.navigator ?? Navigator.of(context, rootNavigator: true);
      if (selfRoute != null && selfRoute.isActive) {
        if (selfRoute.isCurrent) {
          nav.pop();
        } else {
          nav.removeRoute(selfRoute);
        }
      }
    }
    widget.onSnooze?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    final accent = _isSuccess ? AxisColors.success : AxisColors.secondary;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AxisColors.surfaceLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.25),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(isAr, accent),
              const SizedBox(height: 12),
              if (_isSuccess)
                FajrSuccessPanel(isArabic: isAr)
              else ...[
                FajrMathPromptCard(
                  isArabic: isAr,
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
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: AxisFonts.getFont(
                    'Geist',
                    fontSize: 12,
                    color: AxisColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (!_isSuccess && widget.onSnooze != null) ...[
                const SizedBox(height: 10),
                TextButton.icon(
                  key: const ValueKey('fajr_dialog_snooze_button'),
                  onPressed: _handleSnooze,
                  icon: const Icon(
                    Icons.snooze_rounded,
                    size: 18,
                    color: AxisColors.textMuted,
                  ),
                  label: Text(
                    isAr ? 'غفوة ٥ دقائق' : 'Snooze 5 min',
                    style: AxisFonts.getFont(
                      'Geist',
                      fontSize: 13,
                      color: AxisColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isAr, Color accent) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.16),
            shape: BoxShape.circle,
            border: Border.all(color: accent, width: 1.5),
          ),
          child: Icon(
            _isSuccess ? Icons.check_circle_rounded : Icons.wb_twilight_rounded,
            size: 22,
            color: accent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isSuccess
                    ? (isAr ? 'تم التحقق' : 'AWAKE & READY')
                    : (isAr ? 'فحص استيقاظ الفجر' : 'FAJR WAKE-UP CHECK'),
                style: AxisFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _isSuccess ? AxisColors.success : AxisColors.textHigh,
                  letterSpacing: isAr ? 0 : 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isAr ? 'الصلاة خير من النوم' : 'Prayer is better than sleep',
                style: AxisFonts.getFont(
                  'Geist',
                  fontSize: 11,
                  color: AxisColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        if (!_isSuccess)
          IconButton(
            tooltip: isAr ? 'إغلاق' : 'Close',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: AxisColors.textMuted,
            ),
          ),
      ],
    );
  }
}
