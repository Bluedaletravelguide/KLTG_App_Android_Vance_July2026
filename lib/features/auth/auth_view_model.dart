import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/auth_session.dart';
import 'package:kltheguide/data/models/member.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/data/services/api_exception.dart';
import 'package:kltheguide/data/services/launch_flow_store.dart';
import 'package:kltheguide/data/services/sign_in_method_store.dart';

enum AuthStatus {
  /// The launch check ([AuthViewModel.checkSession]) has not finished.
  unknown,

  /// Not signed in.
  guest,

  /// Signed in. [AuthViewModel.member] may still be null if the launch
  /// check could not reach the server; call [AuthViewModel.refreshMember].
  authenticated,
}

/// Why the last sign-in or registration failed, for screens that react to
/// specific cases (a banner with an action, a localized message).
enum AuthFailureKind {
  /// HTTP 409 on register: the email already has an account.
  emailTaken,

  /// HTTP 401 on email sign-in: wrong email or password.
  wrongCredentials,

  /// HTTP 401 on email sign-in for an account that only has Google
  /// sign-in.
  usesGoogle,

  /// No connection or timeout.
  offline,

  /// Anything else: show [AuthFailure.message].
  other,
}

/// The last failed action: its [kind] and the message to show for
/// [AuthFailureKind.other] (the server's own text when it sent one).
class AuthFailure {
  const AuthFailure(this.kind, this.message);

  final AuthFailureKind kind;
  final String message;

  /// Classifies [error]; null for a cancelled Google/Apple sign-in.
  static AuthFailure? from(Exception error) {
    final message = AuthViewModel.messageFor(error);
    if (message == null) return null;
    if (error is ApiException) {
      if (error.isConnectivityProblem) {
        return AuthFailure(AuthFailureKind.offline, message);
      }
      switch (error.statusCode) {
        case 409:
          return AuthFailure(AuthFailureKind.emailTaken, message);
        case 401:
          // The server says "This account uses Google sign-in. ..." for
          // Google-only accounts.
          return AuthFailure(
              error.message.toLowerCase().contains('google')
                  ? AuthFailureKind.usesGoogle
                  : AuthFailureKind.wrongCredentials,
              message);
      }
    }
    return AuthFailure(AuthFailureKind.other, message);
  }
}

/// The result of [AuthViewModel.resendVerification].
enum ResendVerifyOutcome {
  sent,
  alreadyVerified,

  /// One was sent in the last two minutes (HTTP 429).
  tooSoon,
  failed,
}

/// The result of [AuthViewModel.checkEmailVerified].
enum VerifyCheckOutcome {
  verified,
  notVerified,

  /// The server couldn't be asked (offline, error) or a check was already
  /// running.
  failed,
}

/// The result of [AuthViewModel.deleteAccount].
enum DeleteAccountOutcome {
  deleted,

  /// HTTP 401 while the session is still valid: the password is wrong.
  wrongPassword,

  /// The session was rejected; the member is now a guest.
  sessionExpired,

  /// No connection or timeout.
  offline,
  failed,
}

/// The app-wide sign-in state. Registered once at the root of the app;
/// [checkSession] runs at launch.
///
/// With an [AnalyticsService], every successful sign-in sets the analytics
/// user id (and logs `login` / `sign_up` when the user just did it); signing
/// out or an expired session clears it.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(
    this._repository, {
    AnalyticsService? analytics,
    SignInMethodStore? methodStore,
    LaunchFlowStore? launchFlowStore,
  })  : _analytics = analytics,
        _methodStore = methodStore,
        _launchFlowStore = launchFlowStore {
    _expiredSub = _repository.sessionExpired.listen((_) => _becomeGuest());
  }

  final AuthRepository _repository;
  final AnalyticsService? _analytics;
  final SignInMethodStore? _methodStore;

  /// Told about a log out, so the next launch shows Sign In once again.
  final LaunchFlowStore? _launchFlowStore;
  late final StreamSubscription<void> _expiredSub;
  bool _disposed = false;

  AuthStatus _status = AuthStatus.unknown;
  Member? _member;
  bool _isLoading = false;
  String? _errorMessage;
  AuthFailure? _failure;
  bool _showProfilePrompt = false;
  bool _pendingWelcome = false;
  bool _pendingEmailVerification = false;
  bool _verifyBannerDismissed = false;
  bool _resendingVerification = false;
  bool _checkingVerification = false;
  bool _refreshingQuietly = false;
  AuthMethod? _signInMethod;

  AuthStatus get status => _status;
  Member? get member => _member;
  bool get isLoading => _isLoading;

  /// The last failure, ready to show; the server's message as-is when it
  /// sent one. Cleared when the next action starts.
  String? get errorMessage => _errorMessage;

  /// The last failure with its kind; cleared when the next action starts.
  AuthFailure? get failure => _failure;

  /// Whether the last sign-in created the account and the Welcome screen
  /// has not been shown yet. See [takePendingWelcome].
  bool get pendingWelcome => _pendingWelcome;

  /// Returns [pendingWelcome] and clears it, so Welcome shows only once.
  bool takePendingWelcome() {
    final pending = _pendingWelcome;
    _pendingWelcome = false;
    return pending;
  }

  /// Whether the last action was an email sign-up whose address still has
  /// to be verified, and the Verify screen has not been shown yet. Google
  /// and Apple sign-ups never set it (they are already verified). See
  /// [takePendingEmailVerification].
  bool get pendingEmailVerification => _pendingEmailVerification;

  /// Returns [pendingEmailVerification] and clears it, so the Verify
  /// screen shows only once.
  bool takePendingEmailVerification() {
    final pending = _pendingEmailVerification;
    _pendingEmailVerification = false;
    return pending;
  }

  /// Whether Home shows "Please verify your email": a signed-in email
  /// account that hasn't verified, unless dismissed this session.
  bool get showVerifyBanner =>
      isAuthenticated &&
      !_verifyBannerDismissed &&
      (_member?.needsEmailVerification ?? false);

  /// Whether [resendVerification] is running.
  bool get isResendingVerification => _resendingVerification;

  /// Whether [checkEmailVerified] is running.
  bool get isCheckingVerification => _checkingVerification;

  /// Whether to ask the member to complete their profile.
  bool get showProfilePrompt => _showProfilePrompt;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isGuest => _status == AuthStatus.guest;

  /// How the member signed in on this device; null when unknown (signed in
  /// before this was recorded) or signed out.
  AuthMethod? get signInMethod => _signInMethod;

  /// Completes once the launch session check ([checkSession]) has decided
  /// between member and guest.
  Future<void> whenSessionChecked() {
    if (_status != AuthStatus.unknown) return Future.value();
    final done = Completer<void>();
    void listener() {
      if (_status == AuthStatus.unknown) return;
      removeListener(listener);
      done.complete();
    }

    addListener(listener);
    return done.future;
  }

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
    _signInMethod = await _methodStore?.read();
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

  /// Reloads the member in the background (on app resume), without the
  /// loading state or error message other screens show. A rejected token
  /// still signs the user out.
  Future<void> refreshMemberQuietly() async {
    if (!isAuthenticated || _isLoading || _refreshingQuietly) return;
    _refreshingQuietly = true;
    final result = await _repository.me();
    _refreshingQuietly = false;
    if (_disposed || !isAuthenticated) return;
    if (result case Ok(:final value)) {
      _member = value.member;
      _notify();
    }
  }

  /// On app resume: if the member still has to verify their email, reload
  /// them, so the banner goes away once they've clicked the link.
  Future<void> onAppResumed() async {
    if (_member?.needsEmailVerification ?? false) {
      await refreshMemberQuietly();
    }
  }

  /// Asks the server (`appAuthMe`) whether the member has verified their
  /// email ("I've verified"), and keeps the reloaded member. The second
  /// value is a message for [VerifyCheckOutcome.failed], if there is one.
  Future<(VerifyCheckOutcome, String?)> checkEmailVerified() async {
    if (!isAuthenticated || _checkingVerification) {
      return (VerifyCheckOutcome.failed, null);
    }
    _checkingVerification = true;
    _notify();
    final result = await _repository.me();
    _checkingVerification = false;
    if (_disposed) return (VerifyCheckOutcome.failed, null);

    final (VerifyCheckOutcome, String?) outcome;
    switch (result) {
      case Ok(:final value) when isAuthenticated:
        _member = value.member;
        outcome = value.member.needsEmailVerification
            ? (VerifyCheckOutcome.notVerified, null)
            : (VerifyCheckOutcome.verified, null);
      case Ok():
        // Signed out meanwhile.
        outcome = (VerifyCheckOutcome.failed, null);
      case Error(:final error):
        outcome = (VerifyCheckOutcome.failed, messageFor(error));
    }
    _notify();
    return outcome;
  }

  /// Hides the verify-email banner until the app restarts.
  void dismissVerifyBanner() {
    _verifyBannerDismissed = true;
    _notify();
  }

  /// Sends the verification email again. The second value is the server's
  /// message for [ResendVerifyOutcome.tooSoon] and [ResendVerifyOutcome.failed].
  Future<(ResendVerifyOutcome, String?)> resendVerification() async {
    if (_resendingVerification) {
      return (ResendVerifyOutcome.failed, null);
    }
    _resendingVerification = true;
    _notify();
    final result = await _repository.resendVerification();
    _resendingVerification = false;
    if (_disposed) return (ResendVerifyOutcome.failed, null);

    final (ResendVerifyOutcome, String?) outcome;
    switch (result) {
      case Ok(value: ResendVerifyStatus.sent):
        outcome = (ResendVerifyOutcome.sent, null);
      case Ok(value: ResendVerifyStatus.alreadyVerified):
        outcome = (ResendVerifyOutcome.alreadyVerified, null);
      case Error(:final error):
        outcome = (
          error is ApiException && error.statusCode == 429
              ? ResendVerifyOutcome.tooSoon
              : ResendVerifyOutcome.failed,
          messageFor(error),
        );
    }
    _notify();
    // Verified meanwhile: reload so the banner goes away.
    if (outcome.$1 == ResendVerifyOutcome.alreadyVerified) {
      await refreshMemberQuietly();
    }
    return outcome;
  }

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
          _rememberMethod(AuthMethod.email);
          _analytics?.logSignUp(AuthMethod.email);
          // Show "Verify your email" before Welcome.
          _pendingEmailVerification =
              _member?.needsEmailVerification ?? false;
          // The server stores every app registration with signup_source
          // 'app'; used when it doesn't send the field back.
          if (_member?.signupSource.isEmpty ?? true) {
            _analytics?.setSignupSource('app');
          }
        },
      );

  Future<void> login({required String email, required String password}) => _run(
        () => _repository.login(email: email, password: password),
        onSuccess: () {
          _rememberMethod(AuthMethod.email);
          _analytics?.logLogin(AuthMethod.email);
        },
      );

  /// Logged as `sign_up` when the server says it created the account
  /// (`is_new`), otherwise as `login`.
  Future<void> loginWithGoogle() => _run(
        _repository.loginWithGoogle,
        onSuccess: () => _rememberMethod(AuthMethod.google),
        logMethod: AuthMethod.google,
      );

  /// Whether to show a Sign in with Apple button (iOS only for now).
  bool get canLoginWithApple => AuthRepository.supportsAppleSignIn;

  /// Logged like [loginWithGoogle].
  Future<void> loginWithApple() => _run(
        _repository.loginWithApple,
        onSuccess: () => _rememberMethod(AuthMethod.apple),
        logMethod: AuthMethod.apple,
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
    _failure = null;
    _notify();
  }

  /// Clears the last error, e.g. when a screen with a form opens.
  void clearError() {
    if (_errorMessage == null && _failure == null) return;
    _errorMessage = null;
    _failure = null;
    _notify();
  }

  /// Hides the profile prompt for this session.
  void dismissProfilePrompt() {
    _showProfilePrompt = false;
    _notify();
  }

  /// Signs out. The user becomes a guest even if the server call fails.
  /// The next launch shows the Sign In screen once.
  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    _notify();
    await _repository.logout();
    await _launchFlowStore?.resetSignInPrompt();
    _isLoading = false;
    _becomeGuest();
  }

  /// Deletes the member's account (`appAuthDeleteAccount`). On success the
  /// member becomes a guest; data kept on the device (trips, bookmarks,
  /// settings) is left alone. The second value is a message to show for a
  /// failure, if there is one.
  Future<(DeleteAccountOutcome, String?)> deleteAccount({
    String? password,
    bool unsubscribeNewsletter = false,
  }) async {
    if (!isAuthenticated) return (DeleteAccountOutcome.failed, null);
    final result = await _repository.deleteAccount(
      password: (_member?.hasPassword ?? false) ? password : null,
      unsubscribeNewsletter: unsubscribeNewsletter,
    );
    if (_disposed) return (DeleteAccountOutcome.failed, null);

    switch (result) {
      case Ok():
        _becomeGuest();
        return (DeleteAccountOutcome.deleted, null);
      case Error(:final error):
        final message = messageFor(error);
        if (error is ApiException && error.isUnauthorized) {
          if (!_repository.hasToken) {
            _becomeGuest();
            return (DeleteAccountOutcome.sessionExpired, message);
          }
          return (DeleteAccountOutcome.wrongPassword, message);
        }
        return (
          error is ApiException && error.isConnectivityProblem
              ? DeleteAccountOutcome.offline
              : DeleteAccountOutcome.failed,
          message,
        );
    }
  }

  /// Runs a repository call that yields a session, updating the state.
  Future<void> _run(
    Future<Result<AuthSession>> Function() call, {
    VoidCallback? onSuccess,
    void Function(Exception error)? onError,
    AuthMethod? logMethod,
  }) async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _failure = null;
    _notify();

    final result = await call();
    if (_disposed) return;

    switch (result) {
      case Ok(:final value):
        _member = value.member;
        _status = AuthStatus.authenticated;
        _showProfilePrompt = value.showProfile;
        if (value.isNew) _pendingWelcome = true;
        _identify(value.member);
        onSuccess?.call();
        if (logMethod != null) {
          value.isNew
              ? _analytics?.logSignUp(logMethod)
              : _analytics?.logLogin(logMethod);
        }
      case Error(:final error):
        _errorMessage = messageFor(error);
        _failure = AuthFailure.from(error);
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

  void _rememberMethod(AuthMethod method) {
    _signInMethod = method;
    _methodStore?.write(method);
  }

  void _becomeGuest({bool notify = true}) {
    if (_signInMethod != null) _methodStore?.write(null);
    _signInMethod = null;
    _analytics?.clearUser();
    _status = AuthStatus.guest;
    _member = null;
    _showProfilePrompt = false;
    _pendingWelcome = false;
    _pendingEmailVerification = false;
    _verifyBannerDismissed = false;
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
