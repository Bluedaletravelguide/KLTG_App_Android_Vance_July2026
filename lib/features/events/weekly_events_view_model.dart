import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/data/repositories/event_repository.dart';
import 'package:kltheguide/features/auth/auth_view_model.dart';

enum EventsStatus {
  loading,

  /// Has data (possibly cached).
  ready,

  /// The request failed and nothing was cached.
  failed,
}

/// Events of one day, for the All events list.
class EventDay {
  const EventDay(this.day, this.events);

  /// Midnight of the day.
  final DateTime day;
  final List<WeeklyEvent> events;
}

/// This week's free events, shared by Home and the All events page.
///
/// Members get the list (`appWeeklyEvents`); guests only the count
/// (`appWeeklyEventsCount`) for the locked card. Follows [AuthViewModel]:
/// a sign-in loads the list, a sign-out drops it. Ended events are never
/// listed (judged by the city's clock).
class WeeklyEventsViewModel extends ChangeNotifier {
  WeeklyEventsViewModel({
    required EventRepository repository,
    required AuthViewModel auth,
    DateTime Function()? clock,
  })  : _repository = repository,
        _auth = auth,
        _clock = clock ?? BrandConfig.cityNow;

  final EventRepository _repository;
  final AuthViewModel _auth;
  final DateTime Function() _clock;

  StreamSubscription<Object?>? _sub;
  bool? _loadedAsMember;
  bool _disposed = false;

  /// Most events shown in Home's row.
  static const homeLimit = 6;

  // ------------------------------------------------------------- State

  bool get isMember => _auth.isAuthenticated;

  /// The list's state (members).
  EventsStatus status = EventsStatus.loading;
  List<WeeklyEvent> _events = const [];

  /// This week's number of events (guests); null when unknown or failed.
  int? guestCount;

  /// The city's current time.
  DateTime get now => _clock();

  /// Events not yet ended, soonest first.
  List<WeeklyEvent> get upcoming {
    final now = _clock();
    return _events.where((e) => !e.hasEnded(now)).toList();
  }

  /// Home's row: the nearest [homeLimit] upcoming events.
  List<WeeklyEvent> get homeEvents => upcoming.take(homeLimit).toList();

  /// Upcoming events grouped by start day, in order.
  List<EventDay> get byDay {
    final groups = <DateTime, List<WeeklyEvent>>{};
    for (final event in upcoming) {
      groups.putIfAbsent(event.day, () => []).add(event);
    }
    return [for (final e in groups.entries) EventDay(e.key, e.value)];
  }

  // ------------------------------------------------------------ Loading

  void init() {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  void _onAuthChanged() {
    if (_auth.status == AuthStatus.unknown) return;
    final member = _auth.isAuthenticated;
    if (member == _loadedAsMember) return;
    refresh();
  }

  /// Loads the list (member) or the count (guest) again, for
  /// pull-to-refresh. Completes on the first answer.
  Future<void> refresh() {
    if (_auth.status == AuthStatus.unknown) return Future.value();
    final member = _auth.isAuthenticated;
    _sub?.cancel();
    final first = Completer<void>();
    void done() {
      if (!first.isCompleted) first.complete();
      _notify();
    }

    if (member) {
      if (_loadedAsMember != true) {
        status = EventsStatus.loading;
        _events = const [];
      }
      guestCount = null;
      _sub = _repository.watchWeeklyEvents().listen(
        (result) {
          switch (result) {
            case Ok(:final value):
              _events = value;
              status = EventsStatus.ready;
            case Error():
              if (status != EventsStatus.ready) status = EventsStatus.failed;
          }
          done();
        },
        onDone: done,
      );
    } else {
      // A guest never keeps a member's list.
      _events = const [];
      status = EventsStatus.loading;
      _sub = _repository.watchWeeklyEventsCount().listen(
        (result) {
          if (result case Ok(:final value)) guestCount = value;
          done();
        },
        onDone: done,
      );
    }
    _loadedAsMember = member;
    _notify();
    return first.future;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    _sub?.cancel();
    super.dispose();
  }
}
