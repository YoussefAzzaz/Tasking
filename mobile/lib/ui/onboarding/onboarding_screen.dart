import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/core/l10n/onboarding_copy.dart';
import 'package:axis/core/router.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/widget_navigation_service.dart';
import 'package:axis/data/onboarding/onboarding_service.dart';
import 'package:axis/domain/onboarding_flow.dart';
import 'package:axis/ui/common/axis_snackbar.dart';
import 'package:axis/ui/onboarding/onboarding_page_view.dart';
import 'package:axis/ui/onboarding/onboarding_step_style.dart';
import 'package:axis/ui/onboarding/widgets/onboarding_chrome.dart';

/// First-run product tour. Shown once per installation (finish or skip both
/// count) and replayable from Me with [replay] set, in which case nothing is
/// recorded and closing simply returns to the previous screen.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.replay = false, this.returnPath});

  final bool replay;

  /// Location the user was heading to before the tour interrupted (for example
  /// a home screen widget deep link). Validated before use.
  final String? returnPath;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const double _wideBreakpoint = 900;

  final PageController _pageController = PageController();
  OnboardingProgress _progress = const OnboardingProgress();
  bool _finishing = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Duration get _pageDuration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 320);

  void _goTo(OnboardingProgress target) {
    if (target == _progress) return;
    unawaited(_pageController.animateToPage(
      target.index,
      duration: _pageDuration,
      curve: Curves.easeOutCubic,
    ));
  }

  void _next() {
    if (_progress.isLast) {
      _finish(OnboardingOutcome.completed);
    } else {
      _goTo(_progress.next);
    }
  }

  void _back() => _goTo(_progress.previous);

  void _finish(OnboardingOutcome outcome) {
    if (_finishing) return;
    _finishing = true;

    if (widget.replay) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/today');
      }
      return;
    }

    final router = GoRouter.of(context);
    final hint = AppLocalizations.of(context).onboardingSkippedHint;
    final target = sanitizeOnboardingReturnPath(widget.returnPath) ??
        WidgetNavigationService().resolveInitialAuthenticatedRoute();

    // record() flips the status synchronously, so the router can never send the
    // user back here even if persistence is still in flight.
    unawaited(OnboardingService().record(outcome));
    router.go(target);

    if (outcome == OnboardingOutcome.skipped) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          AxisSnackBar.show(ctx, message: hint, icon: Icons.replay_rounded);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = l10n.onboardingPages;
    final wide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;
    final accent = onboardingStyleFor(_progress.step).accent;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return PopScope(
      canPop: _progress.isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight):
              isRtl ? _back : _next,
          const SingleActivator(LogicalKeyboardKey.arrowLeft):
              isRtl ? _next : _back,
          const SingleActivator(LogicalKeyboardKey.escape):
              () => _finish(OnboardingOutcome.skipped),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            backgroundColor: AxisColors.canvasBase,
            body: Stack(
              children: [
                _AmbientGlow(accent: accent),
                SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: Column(
                        children: [
                          OnboardingTopBar(
                            progress: _progress,
                            replay: widget.replay,
                            onSkip: () => _finish(OnboardingOutcome.skipped),
                          ),
                          Expanded(
                            child: PageView.builder(
                              key: const ValueKey('onboarding_page_view'),
                              controller: _pageController,
                              itemCount: OnboardingProgress.total,
                              onPageChanged: (i) => setState(
                                  () => _progress = OnboardingProgress.clamped(i)),
                              itemBuilder: (context, i) => OnboardingPageView(
                                key: ValueKey('onboarding_page_$i'),
                                step: OnboardingStep.values[i],
                                copy: pages[i],
                                wide: wide,
                              ),
                            ),
                          ),
                          OnboardingBottomBar(
                            progress: _progress,
                            accent: accent,
                            onBack: _back,
                            onNext: _next,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft accent-colored glow behind the page that cross-fades between steps.
class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.accent});
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: accent),
          duration: const Duration(milliseconds: 400),
          builder: (context, color, _) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.9),
                radius: 1.1,
                colors: [
                  (color ?? accent).withValues(alpha: 0.16),
                  AxisColors.canvasBase,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
