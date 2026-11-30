import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:axis/core/storage/axis_storage.dart';
import 'package:axis/domain/onboarding_flow.dart';

/// Persists whether this installation has already shown the first-run tour.
///
/// State lives in a local preferences file (offline-first, no Supabase schema
/// or PowerSync rule change) and is per installation. Existing users have no
/// file yet, so they receive the tour exactly once after updating.
class OnboardingService {
  static final OnboardingService _instance = OnboardingService._internal();
  factory OnboardingService() => _instance;
  OnboardingService._internal();

  /// Bump to deliberately re-show a rewritten tour to everyone once.
  static const int currentVersion = 1;

  /// Observed by the router so finishing the tour re-evaluates redirects.
  final ValueNotifier<OnboardingStatus> statusNotifier =
      ValueNotifier<OnboardingStatus>(OnboardingStatus.unknown);

  OnboardingStatus get status => statusNotifier.value;
  bool get isPending => status == OnboardingStatus.pending;

  /// Reads the persisted decision. Never throws: a storage failure must not
  /// block startup, and nagging on every launch would be worse than skipping.
  Future<void> init() async {
    try {
      final file = await AxisStorage.getOnboardingStateFile();
      if (!await file.exists()) {
        statusNotifier.value = OnboardingStatus.pending;
        return;
      }
      statusNotifier.value = _parse(await file.readAsString());
    } catch (e) {
      debugPrint('[Onboarding] Could not read tour state, skipping tour: $e');
      statusNotifier.value = OnboardingStatus.finished;
    }
  }

  /// Visible for tests: decides the status for raw persisted JSON.
  @visibleForTesting
  static OnboardingStatus parseForTesting(String raw) => _parse(raw);

  static OnboardingStatus _parse(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return OnboardingStatus.pending;
      final version = (map['version'] as num?)?.toInt() ?? 0;
      final outcome = map['outcome'] as String?;
      final recorded = outcome == OnboardingOutcome.completed.name ||
          outcome == OnboardingOutcome.skipped.name;
      return recorded && version >= currentVersion
          ? OnboardingStatus.finished
          : OnboardingStatus.pending;
    } on FormatException {
      // A corrupt file means we cannot trust that the tour was seen; show it
      // once more. Recording the outcome rewrites a valid file.
      return OnboardingStatus.pending;
    }
  }

  /// Marks the tour finished immediately (so the UI never re-opens it), then
  /// persists in the background. A failed write only costs a repeat next launch.
  Future<void> record(OnboardingOutcome outcome) async {
    statusNotifier.value = OnboardingStatus.finished;
    try {
      final file = await AxisStorage.getOnboardingStateFile();
      await file.writeAsString(jsonEncode({
        'version': currentVersion,
        'outcome': outcome.name,
        'recorded_at': DateTime.now().toUtc().toIso8601String(),
      }));
    } catch (e) {
      debugPrint('[Onboarding] Could not persist tour outcome: $e');
    }
  }

  /// Test hook to put the singleton into a known state.
  @visibleForTesting
  void debugSetStatus(OnboardingStatus value) => statusNotifier.value = value;
}
