import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/services/launch_flow_store.dart';

/// The first-launch flow (T15):
///
/// * Fresh install: Splash -> Onboarding -> Sign In (once) -> Home.
/// * Update from the old app (old onboarding already seen): Sign In once,
///   then Home.
/// * Later launches: straight to Home. After log out, the next launch shows
///   Sign In once again.
///
/// Loaded before `runApp` ([load]), so the first screen is known at once.
class LaunchFlowViewModel extends ChangeNotifier {
  LaunchFlowViewModel(this._store, LaunchState state)
      : _isFirstLaunch = !state.seenOnboarding,
        _seenOnboarding = state.seenOnboarding,
        _signInPromptDone = state.signInPromptDone;

  static Future<LaunchFlowViewModel> load(LaunchFlowStore store) async =>
      LaunchFlowViewModel(store, await store.read());

  final LaunchFlowStore _store;
  final bool _isFirstLaunch;
  bool _seenOnboarding;
  bool _signInPromptDone;

  /// Whether this launch started with Splash and onboarding (fixed for the
  /// whole run, so permission prompts can wait for a later launch).
  bool get isFirstLaunch => _isFirstLaunch;

  bool get seenOnboarding => _seenOnboarding;

  /// Whether the shell should show the Sign In screen once before anything
  /// else (unless the member is already signed in).
  bool get signInPromptPending => !_signInPromptDone;

  Future<void> completeOnboarding() async {
    if (_seenOnboarding) return;
    _seenOnboarding = true;
    notifyListeners();
    await _store.markOnboardingSeen();
  }

  Future<void> completeSignInPrompt() async {
    if (_signInPromptDone) return;
    _signInPromptDone = true;
    notifyListeners();
    await _store.markSignInPromptDone();
  }
}
