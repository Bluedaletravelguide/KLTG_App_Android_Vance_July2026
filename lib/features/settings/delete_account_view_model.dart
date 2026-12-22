import 'package:flutter/foundation.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

/// State of the Delete account screen: the newsletter checkbox, the
/// request in flight and its last failure. The deletion itself goes
/// through [AuthViewModel.deleteAccount], which signs the member out.
class DeleteAccountViewModel extends ChangeNotifier {
  DeleteAccountViewModel(this._auth);

  final AuthViewModel _auth;
  bool _disposed = false;

  bool _unsubscribeNewsletter = false;
  bool _isDeleting = false;
  DeleteAccountOutcome? _failure;
  String? _failureMessage;

  /// Whether the member has a password to confirm with (`has_password`);
  /// Google/Apple-only accounts don't.
  bool get needsPassword => _auth.member?.hasPassword ?? false;

  bool get unsubscribeNewsletter => _unsubscribeNewsletter;
  bool get isDeleting => _isDeleting;

  /// The last failure (never [DeleteAccountOutcome.deleted]); cleared when
  /// the next attempt starts.
  DeleteAccountOutcome? get failure => _failure;

  /// The server's message for [DeleteAccountOutcome.failed], if any.
  String? get failureMessage => _failureMessage;

  void setUnsubscribeNewsletter(bool value) {
    if (_unsubscribeNewsletter == value) return;
    _unsubscribeNewsletter = value;
    _notify();
  }

  /// Deletes the account. Returns the outcome; on anything but
  /// [DeleteAccountOutcome.deleted] the failure is kept for the screen.
  Future<DeleteAccountOutcome> delete({String? password}) async {
    if (_isDeleting) return DeleteAccountOutcome.failed;
    _isDeleting = true;
    _failure = null;
    _failureMessage = null;
    _notify();

    final (outcome, message) = await _auth.deleteAccount(
      password: needsPassword ? password : null,
      unsubscribeNewsletter: _unsubscribeNewsletter,
    );
    _isDeleting = false;
    if (outcome != DeleteAccountOutcome.deleted) {
      _failure = outcome;
      _failureMessage = message;
    }
    _notify();
    return outcome;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
