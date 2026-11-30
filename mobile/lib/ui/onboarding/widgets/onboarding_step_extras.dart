import 'package:flutter/material.dart';
import 'package:axis/domain/onboarding_flow.dart';
import 'package:axis/ui/onboarding/widgets/onboarding_adhan_check_card.dart';
import 'package:axis/ui/onboarding/widgets/onboarding_language_picker.dart';
import 'package:axis/ui/onboarding/widgets/onboarding_quick_add_example.dart';
import 'package:axis/ui/onboarding/widgets/onboarding_widget_showcase.dart';

/// Step-specific content shown above a page's feature points, such as the
/// language picker on the welcome page or the widget previews on the widgets page.
class OnboardingStepExtras extends StatelessWidget {
  const OnboardingStepExtras({
    super.key,
    required this.step,
    required this.accent,
  });

  final OnboardingStep step;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final Widget? extra = switch (step) {
      OnboardingStep.welcome => const OnboardingLanguagePicker(),
      OnboardingStep.plan => const OnboardingQuickAddExample(),
      OnboardingStep.widgets => OnboardingWidgetShowcase(accent: accent),
      OnboardingStep.ready => const OnboardingAdhanCheckCard(),
      _ => null,
    };
    if (extra == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: extra);
  }
}
