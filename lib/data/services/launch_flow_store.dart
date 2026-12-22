import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the first-launch flow has already shown on this device.
@immutable
class LaunchState {
  const LaunchState({
    required this.seenOnboarding,
    required this.signInPromptDone,
  });

  /// Splash and onboarding were shown (new app), or the old app's
  /// onboarding was (an update).
  final bool seenOnboarding;

  /// The Sign In screen was shown once at launch and closed (signed in or
  /// "Explore as guest"). Reset on log out.
  final bool signInPromptDone;
}

/// Keeps [LaunchState] in shared preferences.
///
/// Uses the old app's `has_seen_onboarding` key, so people updating from
/// it skip the new onboarding. Never throws: a storage failure is logged
/// and treated as "already shown", so a broken store never traps anyone in
/// onboarding.
class LaunchFlowStore {
  /// Written by the old onboarding (`OnboardingService`) and by this store.
  static const onboardingKey = 'has_seen_onboarding';
  static const signInPromptKey = 'sign_in_prompt_done';

  /// Written on every launch by the old main screen's voucher check: an
  /// old-app user who never saw the old onboarding (it came later) has it.
  static const _oldAppUsageKey = 'seen_voucher_ids';

  Future<LaunchState> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return LaunchState(
        seenOnboarding: prefs.getBool(onboardingKey) ??
            prefs.containsKey(_oldAppUsageKey),
        signInPromptDone: prefs.getBool(signInPromptKey) ?? false,
      );
    } on Exception catch (e) {
      debugPrint('LaunchFlowStore.read failed: $e');
      return const LaunchState(seenOnboarding: true, signInPromptDone: true);
    }
  }

  Future<void> markOnboardingSeen() => _write(onboardingKey, true);

  Future<void> markSignInPromptDone() => _write(signInPromptKey, true);

  /// After log out: the next launch shows the Sign In screen once again.
  Future<void> resetSignInPrompt() => _write(signInPromptKey, false);

  Future<void> _write(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } on Exception catch (e) {
      debugPrint('LaunchFlowStore write $key failed: $e');
    }
  }
}
