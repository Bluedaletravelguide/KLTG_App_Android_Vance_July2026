import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/repositories/trip_repository.dart';
import 'package:kltheguide/data/services/reminder_scheduler.dart';
import 'package:kltheguide/models/trip_day.dart';

/// Keeps the scheduled notifications in step with the reminders saved in
/// the trip, whatever changes the trip: My Trip, the old trip pages, Maps.
///
/// * [start] (at launch) schedules every saved reminder still to come and
///   drops any left over, so reminders survive app updates.
/// * After that, each change is compared with the last: a removed item or
///   reminder cancels its notification, a new or changed one (time, place
///   moved to another day) schedules it again.
class TripReminderSync {
  TripReminderSync(
    this._repository,
    this._scheduler, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final TripRepository _repository;
  final ReminderScheduler _scheduler;
  final DateTime Function() _clock;

  Map<String, TripReminder> _current = const {};
  bool _started = false;
  bool _disposed = false;

  /// Scheduler calls run one after another, in order.
  Future<void> _queue = Future.value();

  /// Done when the pending scheduler calls have run (for tests).
  @visibleForTesting
  Future<void> get idle => _queue;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _repository.load();
    if (_disposed) return;
    _current = remindersIn(_repository.days.value);
    _repository.days.addListener(_onChanged);
    final upcoming = _current.values.where(_isUpcoming).toList();
    _enqueue(() => _scheduler.replaceAll(upcoming));
    await _queue;
  }

  void _onChanged() {
    final next = remindersIn(_repository.days.value);
    final previous = _current;
    _current = next;
    for (final id in previous.keys) {
      if (!next.containsKey(id)) _enqueue(() => _scheduler.cancel(id));
    }
    next.forEach((id, reminder) {
      if (previous[id] == reminder) return;
      _enqueue(() => _isUpcoming(reminder)
          ? _scheduler.schedule(reminder)
          : _scheduler.cancel(id));
    });
  }

  bool _isUpcoming(TripReminder r) => r.at.isAfter(_clock());

  void _enqueue(Future<void> Function() call) {
    _queue = _queue.then((_) => call()).catchError((Object e) {
      debugPrint('Trip reminder scheduling failed: $e');
    });
  }

  /// Every reminder in [days], by item id.
  static Map<String, TripReminder> remindersIn(List<TripDay> days) => {
        for (final day in days)
          for (final item in day.items)
            if (item.reminderAt != null && item.id.isNotEmpty)
              item.id: TripReminder(
                itemId: item.id,
                at: item.reminderAt!,
                title: item.title,
                dayLabel: day.label,
              ),
      };

  void dispose() {
    _disposed = true;
    if (_started) _repository.days.removeListener(_onChanged);
  }
}
