import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/repositories/auth_repository.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

/// Forgot password (design 25): sends the reset link, then shows "Check
/// your inbox" on the same screen. "Resend link" unlocks [cooldown] after
/// the last send (the server's own limit is two minutes).
///
/// The server answers the same whether or not the account exists, so the
/// success state never claims an account was found.
class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel(
    this._repository, {
    this.cooldown = const Duration(minutes: 2),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AuthRepository _repository;
  final Duration cooldown;
  final DateTime Function() _clock;

  bool _isSending = false;
  bool _sent = false;
  String _email = '';
  AuthFailure? _failure;
  DateTime? _sentAt;
  Timer? _ticker;
  bool _disposed = false;

  bool get isSending => _isSending;

  /// Whether the "Check your inbox" state shows.
  bool get sent => _sent;

  /// The address the link was sent to.
  String get email => _email;

  /// The last failure; null after a successful send.
  AuthFailure? get failure => _failure;

  /// Time left before "Resend link" is enabled; zero when it is.
  Duration get resendRemaining {
    final sentAt = _sentAt;
    if (sentAt == null) return Duration.zero;
    final left = cooldown - _clock().difference(sentAt);
    return left.isNegative ? Duration.zero : left;
  }

  bool get canResend => _sent && !_isSending && resendRemaining == Duration.zero;

  /// Sends the link to [email]. Returns whether it was accepted.
  Future<bool> send(String email) async {
    if (_isSending) return false;
    _isSending = true;
    _failure = null;
    _notify();

    final result = await _repository.forgotPassword(email.trim());
    if (_disposed) return false;
    _isSending = false;
    switch (result) {
      case Ok():
        _email = email.trim();
        _sent = true;
        _sentAt = _clock();
        _startTicker();
      case Error(:final error):
        _failure = AuthFailure.from(error);
    }
    _notify();
    return result is Ok;
  }

  /// Sends the link again to the same address.
  Future<bool> resend() async {
    if (!canResend) return false;
    return send(_email);
  }

  /// Back to the form (e.g. to fix a typo in the address).
  void editEmail() {
    _sent = false;
    _failure = null;
    _notify();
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
    super.dispose();
  }
}
