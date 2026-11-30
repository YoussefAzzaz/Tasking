import 'package:flutter/material.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/domain/onboarding_flow.dart';

/// Visual identity of one tour step: hero icon, accent, and one icon per point.
class OnboardingStepStyle {
  const OnboardingStepStyle(this.icon, this.accent, this.pointIcons);
  final IconData icon;
  final Color accent;
  final List<IconData> pointIcons;
}

/// Icon and accent per step. Point icon counts must equal the copy point counts
/// (enforced by `onboarding_flow_test.dart`).
OnboardingStepStyle onboardingStyleFor(OnboardingStep step) {
  switch (step) {
    case OnboardingStep.welcome:
      return const OnboardingStepStyle(Icons.hub_rounded, AxisColors.primary, [
        Icons.cloud_off_rounded,
        Icons.translate_rounded,
      ]);
    case OnboardingStep.plan:
      return const OnboardingStepStyle(
          Icons.view_timeline_rounded, AxisColors.secondary, [
        Icons.bolt_rounded,
        Icons.calendar_month_rounded,
        Icons.timer_rounded,
      ]);
    case OnboardingStep.deen:
      return const OnboardingStepStyle(
          Icons.mosque_rounded, AxisColors.tertiary, [
        Icons.notifications_active_rounded,
        Icons.local_fire_department_rounded,
        Icons.edit_note_rounded,
      ]);
    case OnboardingStep.widgets:
      return const OnboardingStepStyle(
          Icons.widgets_rounded, AxisColors.secondary, [
        Icons.checklist_rounded,
        Icons.access_time_rounded,
        Icons.local_fire_department_rounded,
      ]);
    case OnboardingStep.ready:
      return const OnboardingStepStyle(
          Icons.check_circle_rounded, AxisColors.tertiary, [
        Icons.explore_rounded,
        Icons.replay_rounded,
      ]);
  }
}
