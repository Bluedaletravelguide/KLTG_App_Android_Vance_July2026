import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_exception.dart';

enum AuthStatus {
  /// The launch check ([AuthViewModel.checkSession]) has not finished.
  unknown,

  /// Not signed in.
  guest,

  /// Signed in. [AuthViewModel.member] may still be null if the launch
  /// check could not reach the server; call [AuthViewModel.refreshMember].
  authenticated,
}

/// The app-wide sign-in state. Registered once at the root of the app;
/// [checkSession] runs at launch.
///
/// With an [AnalyticsService], every successful sign-in sets the analytics
/// user id (and logs `login` / `sign_up` when the user just did it); signing
/// out or an expired session clears it.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository, {AnalyticsService? analytics})
      : _analytics = analytics {
    _expiredSub = _repository.sessionExpired.listen((_) => _becomeGuest());
  }

  final AuthRepository _repository;
  final AnalyticsService? _analytics;
  late final StreamSubscription<void> _expiredSub;
  bool _disposed = false;

  AuthStatus _status = AuthStatus.unknown;
  Member? _member;
  bool _isLoading = false;
  String? _errorMessage;
  bool _showProfilePrompt = false;

  AuthStatus get status => _status;
  Member? get member => _member;
  bool get isLoading => _isLoading;

  /// The last failure, ready to show; the server's message as-is when it
  /// sent one. Cleared when the next action starts.
  String? get errorMessage => _errorMessage;

  /// Whether to ask the member to complete their profile.
  bool get showProfilePrompt => _showProfilePrompt;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isGuest => _status == AuthStatus.guest;

  /// Launch check: a saved token is verified with the server. A rejected
  /// token (401) is cleared and the user becomes a guest. If the server
  /// cannot be reached, the token is kept and the user stays signed in
  /// without member details.
  Future<void> checkSession() async {
    if (!await _repository.restoreToken()) {
      _status = AuthStatus.guest;
      _notify();
      return;
    }
    await _run(_repository.me, onError: (error) {
      if (error is ApiException && error.isUnauthorized) {
        _becomeGuest(notify: false);
      } else {
        _status = AuthStatus.authenticated;
      }
    });
  }

  /// Reloads the member from the server (`appAuthMe`).
  Future<void> refreshMember() => _run(_repository.me);

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _run(
        () => _repository.register(
          email: email,
          password: password,
          displayName: displayName,
        ),
        onSuccess: () {
          _analytics?.logSignUp(AuthMethod.email);
          // The server stores every app registration with signup_source
          // 'app'; used when it doesn't send the field back.
          if (_member?.signupSource.isEmpty ?? true) {
            _analytics?.setSignupSource('app');
          }
        },
      );

  Future<void> login({required String email, required String password}) => _run(
        () => _repository.login(email: email, password: password),
        onSuccess: () => _analytics?.logLogin(AuthMethod.email),
      );

  /// Logged as `login`: the server doesn't say whether this created the
  /// account.
  Future<void> loginWithGoogle() => _run(
        _repository.loginWithGoogle,
        onSuccess: () => _analytics?.logLogin(AuthMethod.google),
      );

  /// Whether to show a Sign in with Apple button (iOS only for now).
  bool get canLoginWithApple => AuthRepository.supportsAppleSignIn;

  /// Logged as `login`, like [loginWithGoogle].
  Future<void> loginWithApple() => _run(
        _repository.loginWithApple,
        onSuccess: () => _analytics?.logLogin(AuthMethod.apple),
      );

  Future<void> updateProfile({
    required String displayName,
    required String ageGroup,
    required String country,
    required String state,
    required List<String> interests,
    required bool newsletter,
  }) =>
      _run(
        () => _repository.updateProfile(
          displayName: displayName,
          ageGroup: ageGroup,
          country: country,
          state: state,
          interests: interests,
          newsletter: newsletter,
        ),
        onSuccess: () => _showProfilePrompt = false,
      );

  /// Continues without an account. Does nothing while signed in: use
  /// [logout] for that.
  void continueAsGuest() {
    if (_status == AuthStatus.authenticated) return;
    _status = AuthStatus.guest;
    _errorMessage = null;
    _notify();
  }

  /// Hides the profile prompt for this session.
  void dismissProfilePrompt() {
    _showProfilePrompt = false;
    _notify();
  }

  /// Signs out. The user becomes a guest even if the server call fails.
  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    _notify();
    await _repository.logout();
    _isLoading = false;
    _becomeGuest();
  }

  /// Runs a repository call that yields a session, updating the state.
  Future<void> _run(
    Future<Result<AuthSession>> Function() call, {
    VoidCallback? onSuccess,
    void Function(Exception error)? onError,
  }) async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();

    final result = await call();
    if (_disposed) return;

    switch (result) {
      case Ok(:final value):
        _member = value.member;
        _status = AuthStatus.authenticated;
        _showProfilePrompt = value.showProfile;
        _identify(value.member);
        onSuccess?.call();
      case Error(:final error):
        _errorMessage = messageFor(error);
        onError?.call(error);
    }
    _isLoading = false;
    _notify();
  }

  /// Links analytics to the member (also on the launch session check, so
  /// a returning member keeps their user id).
  void _identify(Member member) {
    final analytics = _analytics;
    if (analytics == null) return;
    analytics.setUserId(member.id);
    if (member.signupSource.isNotEmpty) {
      analytics.setSignupSource(member.signupSource);
    }
  }

  void _becomeGuest({bool notify = true}) {
    _analytics?.clearUser();
    _status = AuthStatus.guest;
    _member = null;
    _showProfilePrompt = false;
    if (notify) _notify();
  }

  /// A user-facing message for [error]; null for a cancelled sign-in.
  @visibleForTesting
  static String? messageFor(Exception error) => switch (error) {
        AuthCancelledException() => null,
        ApiException(isConnectivityProblem: true) =>
          'No internet connection. Please try again.',
        ApiException(:final message) => message,
        FormatException() => 'Unexpected response from server.',
        _ => 'Something went wrong. Please try again.',
      };

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _expiredSub.cancel();
    super.dispose();
  }
}
