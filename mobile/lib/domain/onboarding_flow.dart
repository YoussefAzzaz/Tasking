/// Ordered steps of the first-run product tour. Pure Dart: no UI or storage imports.
///
/// The enum order is the display order. Localized copy and visual styling are
/// keyed by [OnboardingStep.index], so adding a step requires adding matching
/// copy (EN + AR) and a style entry; `onboarding_flow_test.dart` enforces this.
enum OnboardingStep {
  welcome,
  plan,
  deen,
  widgets,
  ready,
}

/// How a tour session ended. Both outcomes mean the tour is never auto-shown again.
enum OnboardingOutcome { completed, skipped }

/// Lifecycle of the persisted "has the user seen the tour" decision.
enum OnboardingStatus {
  /// Persisted state has not been read yet (startup in progress, or storage failed).
  /// Treated as "do not show" so the tour can never block startup.
  unknown,

  /// No finished tour is recorded for this installation: show it once.
  pending,

  /// The tour was completed or skipped: never auto-show again.
  finished,
}

/// Immutable cursor over the tour steps with clamped navigation.
class OnboardingProgress {
  const OnboardingProgress([this.index = 0]);

  final int index;

  static int get total => OnboardingStep.values.length;

  OnboardingStep get step => OnboardingStep.values[index];
  bool get isFirst => index == 0;
  bool get isLast => index == total - 1;

  /// Fraction of the tour reached, in `(0, 1]`.
  double get fraction => (index + 1) / total;

  OnboardingProgress get next => isLast ? this : OnboardingProgress(index + 1);
  OnboardingProgress get previous =>
      isFirst ? this : OnboardingProgress(index - 1);

  /// Builds a progress from an arbitrary page index, clamping into range.
  factory OnboardingProgress.clamped(int rawIndex) =>
      OnboardingProgress(rawIndex.clamp(0, total - 1));

  @override
  bool operator ==(Object other) =>
      other is OnboardingProgress && other.index == index;

  @override
  int get hashCode => index.hashCode;
}

/// Pure routing decision for the tour, kept free of GoRouter so it is unit-testable.
///
/// Returns the location to redirect to, or `null` to leave navigation untouched.
String? resolveOnboardingRedirect({
  required String matchedLocation,
  required Uri uri,
  required bool hasSession,
  required OnboardingStatus status,
  required String Function() resolveHome,
}) {
  const onboardingPath = '/onboarding';
  const exempt = {'/splash', '/auth', onboardingPath};

  if (matchedLocation == onboardingPath) {
    if (!hasSession) return null; // The auth guard sends signed-out users to /auth.
    final isReplay = uri.queryParameters['replay'] == '1';
    if (isReplay || status == OnboardingStatus.pending) return null;
    return sanitizeOnboardingReturnPath(uri.queryParameters['from']) ??
        resolveHome();
  }

  if (!hasSession || exempt.contains(matchedLocation)) return null;
  if (status != OnboardingStatus.pending) return null;

  return Uri(
    path: onboardingPath,
    queryParameters: {'from': uri.toString()},
  ).toString();
}

/// Accepts only in-app absolute paths that cannot loop back into the tour or auth.
String? sanitizeOnboardingReturnPath(String? raw) {
  if (raw == null || raw.isEmpty || !raw.startsWith('/')) return null;
  if (raw.startsWith('//')) return null;
  final path = Uri.tryParse(raw)?.path;
  if (path == null) return null;
  if (const {'/onboarding', '/auth', '/splash'}.contains(path)) return null;
  return raw;
}
