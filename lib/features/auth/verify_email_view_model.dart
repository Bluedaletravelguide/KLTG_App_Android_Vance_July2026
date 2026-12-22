import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/services/mail_app_service.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

/// "Verify your email", shown after an email sign-up and before Welcome.
///
/// - [checkVerified] ("I've verified") asks the server; when the address
///   is verified, [verified] turns true and the page moves on to Welcome.
///   Otherwise [notVerifiedYet] is set.
/// - [onAppResumed] does the same check quietly when the user comes back
///   from their email app. A verification seen by any other reload of the
///   member (e.g. the shell's own resume check) also sets [verified].
/// - [resend] sends the email again. It is locked for [cooldown] after each
///   send, starting with the one registration just sent (the server's own
///   limit is two minutes and answers 429 within it).
/// - [openMailApp] is offered only when [canOpenMailApp].
/// - [signedOut] turns true if the session ends (e.g. a rejected token),
///   so the page can close.
class VerifyEmailViewModel extends ChangeNotifier {
  VerifyEmailViewModel(
    this._auth,
    this._mailApp, {
    this.cooldown = const Duration(minutes: 2),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _sentAt = _clock();
    _startTicker();
    _auth.addListener(_onAuthChanged);
    _loadMailApp();
  }

  final AuthViewModel _auth;
  final MailAppService _mailApp;
  final Duration cooldown;
  final DateTime Function() _clock;

  DateTime? _sentAt;
  Timer? _ticker;
  bool _canOpenMailApp = false;
  bool _checking = false;
  bool _resending = false;
  bool _notVerifiedYet = false;
  String? _errorMessage;
  bool _verified = false;
  bool _signedOut = false;
  bool _disposed = false;

  /// The address the link was sent to.
  String get email => _auth.member?.email ?? '';

  /// Whether to show "Open email app".
  bool get canOpenMailApp => _canOpenMailApp;

  /// Whether "I've verified" is waiting for the server.
  bool get isChecking => _checking;

  bool get isResending => _resending;

  /// The last "I've verified" found the address not verified yet.
  bool get notVerifiedYet => _notVerifiedYet;

  /// The last "I've verified" couldn't reach the server; null otherwise.
  String? get errorMessage => _errorMessage;

  /// The address is verified: continue to Welcome.
  bool get verified => _verified;

  /// The member is no longer signed in.
  bool get signedOut => _signedOut;

  /// Time left before "Resend email" is enabled; zero when it is.
  Duration get resendRemaining {
    final sentAt = _sentAt;
    if (sentAt == null) return Duration.zero;
    final left = cooldown - _clock().difference(sentAt);
    return left.isNegative ? Duration.zero : left;
  }

  bool get canResend =>
      !_resending && !_verified && resendRemaining == Duration.zero;

  /// "I've verified".
  Future<void> checkVerified() => _check(quiet: false);

  /// Back from the background (likely from the email app): check without
  /// showing "not verified yet" or errors.
  Future<void> onAppResumed() => _check(quiet: true);

  Future<void> _check({required bool quiet}) async {
    if (_checking || _verified || _signedOut) return;
    _checking = true;
    if (!quiet) {
      _notVerifiedYet = false;
      _errorMessage = null;
    }
    _notify();

    final (outcome, message) = await _auth.checkEmailVerified();
    if (_disposed) return;
    _checking = false;
    switch (outcome) {
      case VerifyCheckOutcome.verified:
        _verified = true;
      case VerifyCheckOutcome.notVerified:
        if (!quiet) _notVerifiedYet = true;
      case VerifyCheckOutcome.failed:
        // Null message: another check was running; its result arrives
        // through _onAuthChanged.
        if (!quiet) _errorMessage = message;
    }
    _notify();
  }

  /// Sends the verification email again. Returns the outcome and, for
  /// [ResendVerifyOutcome.tooSoon] and [ResendVerifyOutcome.failed], the
  /// server's message to show.
  Future<(ResendVerifyOutcome, String?)> resend() async {
    if (!canResend) return (ResendVerifyOutcome.failed, null);
    _resending = true;
    _notVerifiedYet = false;
    _errorMessage = null;
    _notify();

    final result = await _auth.resendVerification();
    if (_disposed) return result;
    _resending = false;
    switch (result.$1) {
      case ResendVerifyOutcome.sent:
      // 429: one was sent less than two minutes ago (e.g. from the Home
      // banner); wait again rather than letting the user hit the limit.
      case ResendVerifyOutcome.tooSoon:
        _sentAt = _clock();
        _startTicker();
      case ResendVerifyOutcome.alreadyVerified:
        _verified = true;
      case ResendVerifyOutcome.failed:
        break;
    }
    _notify();
    return result;
  }

  /// Opens the email app; hides the button if it turns out it can't.
  Future<void> openMailApp() async {
    final opened = await _mailApp.open();
    if (!opened && !_disposed) {
      _canOpenMailApp = false;
      _notify();
    }
  }

  Future<void> _loadMailApp() async {
    final can = await _mailApp.canOpen();
    if (_disposed || can == _canOpenMailApp) return;
    _canOpenMailApp = can;
    _notify();
  }

  void _onAuthChanged() {
    if (_verified || _signedOut) return;
    if (!_auth.isAuthenticated) {
      _signedOut = true;
      _notify();
      return;
    }
    final member = _auth.member;
    if (member != null && !member.needsEmailVerification) {
      _verified = true;
      _notify();
    }
  }

  /// Ticks once a second while the resend countdown runs.
  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendRemaining == Duration.zero) timer.cancel();
      _notify();
    });
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
