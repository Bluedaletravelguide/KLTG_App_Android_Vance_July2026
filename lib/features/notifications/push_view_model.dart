import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:kltheguide/data/repositories/push_repository.dart';
import 'package:kltheguide/data/services/push_messaging_service.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';
import 'package:kltheguide/services/notification_inbox_service.dart';

/// App-wide push notification state (created at launch, not lazy).
///
/// * Keeps the `weekly_events` topic in step with the session: subscribed
///   while a member is signed in (and the toggle and permission allow it),
///   unsubscribed on log out, account deletion or an expired session.
///   Re-checked when the app comes back (permission changed in system
///   settings).
/// * Turns a tapped weekly-events notification into an
///   [openEventsRequest], which the shell acts on (Sign In first for a
///   guest, then the All events page).
/// * Records received and tapped notifications in the in-app inbox.
class PushViewModel extends ChangeNotifier {
  PushViewModel(
      {required PushRepository repository, required AuthViewModel auth})
      : _repository = repository,
        _auth = auth;

  final PushRepository _repository;
  final AuthViewModel _auth;
  final List<StreamSubscription<Object?>> _subs = [];
  AppLifecycleListener? _lifecycle;
  bool? _wasMember;
  bool _disposed = false;

  int _openEventsRequest = 0;

  /// Counts weekly-events notification taps, so the shell opens the
  /// events list once per tap (also for a tap that launched the app,
  /// before the shell existed).
  int get openEventsRequest => _openEventsRequest;

  /// Starts listening; call once at launch.
  Future<void> init() async {
    final service = _repository.service;
    _auth.addListener(_onAuthChanged);
    _lifecycle = AppLifecycleListener(onResume: _repository.sync);
    await service.init();
    if (_disposed) return;
    _subs
      ..add(service.received.listen((push) {
        NotificationInboxService.add(push.title ?? '', push.body ?? '');
      }))
      ..add(service.opened.listen(_onOpened));
    _onAuthChanged();

    final initial = await service.initialOpened();
    if (initial != null && !_disposed) _onOpened(initial);
  }

  void _onAuthChanged() {
    // Unknown (session check still running): wait.
    if (_auth.status == AuthStatus.unknown) return;
    final member = _auth.isAuthenticated;
    if (member == _wasMember) return;
    _wasMember = member;
    _repository.setMember(member);
  }

  void _onOpened(PushMessage push) {
    // Shown while the app was closed or in the background: not in the
    // inbox yet. (Ones shown while open were recorded on arrival.)
    if (!push.shownInApp && (push.title ?? '').isNotEmpty) {
      NotificationInboxService.add(push.title ?? '', push.body ?? '');
    }
    if (push.isWeeklyEvents) {
      _openEventsRequest++;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    _lifecycle?.dispose();
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }
}
