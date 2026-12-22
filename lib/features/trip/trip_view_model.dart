import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/repositories/trip_repository.dart';
import 'package:kltheguide/data/services/reminder_scheduler.dart';
import 'package:kltheguide/data/services/trip_reminder_sync.dart';
import 'package:kltheguide/models/trip_day.dart';
import 'package:kltheguide/models/trip_item.dart';

/// Why a typed cost was refused.
enum CostError { invalid, tooLarge }

/// A typed cost, checked: [value] is null for an empty field (no cost).
class CostInput {
  const CostInput._(this.value, this.error);

  final double? value;
  final CostError? error;

  bool get isValid => error == null;

  /// Highest cost accepted for one place, in MYR.
  static const max = 1000000.0;

  /// Accepts "25", "25.5", "25.50", "1,250.00", "RM 25" and "25,50" (a
  /// comma as decimal point); refuses negatives, letters and more than two
  /// decimals.
  static CostInput parse(String text) {
    var t = text.trim().replaceFirst(RegExp(r'^RM\s*', caseSensitive: false), '');
    if (t.isEmpty) return const CostInput._(null, null);
    if (RegExp(r'^\d+,\d{1,2}$').hasMatch(t)) {
      t = t.replaceFirst(',', '.');
    } else if (RegExp(r'^\d{1,3}(,\d{3})+(\.\d{1,2})?$').hasMatch(t)) {
      t = t.replaceAll(',', '');
    }
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(t)) {
      return const CostInput._(null, CostError.invalid);
    }
    final value = double.parse(t);
    if (value > max) return const CostInput._(null, CostError.tooLarge);
    return CostInput._(value, null);
  }
}

/// What [TripViewModel.setReminder] did.
enum ReminderOutcome { set, cleared, inPast, permissionDenied }

/// My Trip's state: the days, the day shown and the totals; edits go to
/// the [TripRepository]. Registered once at the root of the app (not
/// lazy), so saved reminders are rescheduled at launch and places added
/// anywhere (Place Detail, Maps) show up here at once.
class TripViewModel extends ChangeNotifier {
  TripViewModel({
    required TripRepository repository,
    required ReminderScheduler reminders,
    DateTime Function()? clock,
  })  : _repository = repository,
        _reminders = reminders,
        _clock = clock ?? DateTime.now,
        _sync = TripReminderSync(repository, reminders, clock: clock) {
    _repository.days.addListener(_onDaysChanged);
  }

  final TripRepository _repository;
  final ReminderScheduler _reminders;
  final DateTime Function() _clock;
  final TripReminderSync _sync;
  bool _disposed = false;

  bool _isLoaded = false;
  int _selectedDay = 0;

  bool get isLoaded => _isLoaded;
  List<TripDay> get days => _repository.days.value;
  bool get isEmpty => days.isEmpty;

  /// The day shown (0 when there are none).
  int get selectedDay =>
      days.isEmpty ? 0 : _selectedDay.clamp(0, days.length - 1);
  TripDay? get currentDay => days.isEmpty ? null : days[selectedDay];

  double dayTotal(int index) => days[index].totalCost;
  double get tripTotal => days.fold(0.0, (sum, d) => sum + d.totalCost);

  /// Loads the trip and reschedules its reminders.
  Future<void> init() async {
    await _repository.load();
    _isLoaded = true;
    _notify();
    await _sync.start();
  }

  void selectDay(int index) {
    if (index == _selectedDay || index < 0 || index >= days.length) return;
    _selectedDay = index;
    _notify();
  }

  /// Adds a day and shows it.
  Future<void> addDay() async {
    _selectedDay = await _repository.addDay();
    _notify();
  }

  /// Removes the day shown.
  Future<void> removeDay(int index) async {
    await _repository.removeDay(index);
    if (_selectedDay >= index && _selectedDay > 0) _selectedDay--;
    _notify();
  }

  /// [ReorderableListView]'s indices: [newIndex] counts the item itself.
  Future<void> reorder(int oldIndex, int newIndex) => _repository.reorderItem(
        selectedDay,
        oldIndex,
        newIndex > oldIndex ? newIndex - 1 : newIndex,
      );

  /// False when that day already has the place.
  Future<bool> moveItem(TripItem item, int toDay) =>
      _repository.moveItem(item.id, toDay);

  /// Moves [item] to a new day at the end.
  Future<bool> moveItemToNewDay(TripItem item) async =>
      _repository.moveItem(item.id, await _repository.addDay());

  /// Removes [item]; pass the result to [undoRemove] to put it back. Its
  /// reminder is cancelled (and comes back with undo).
  Future<RemovedTripItem?> removeItem(TripItem item) =>
      _repository.removeItem(item.id);

  Future<void> undoRemove(RemovedTripItem removed) =>
      _repository.restoreItem(removed);

  Future<void> setCost(TripItem item, double? cost) =>
      _repository.setCost(item.id, cost);

  /// Sets a reminder at [at] (asking for notification permission first,
  /// only now), or clears it with null.
  Future<ReminderOutcome> setReminder(TripItem item, DateTime? at) async {
    if (at == null) {
      await _repository.setReminder(item.id, null);
      return ReminderOutcome.cleared;
    }
    if (!at.isAfter(_clock())) return ReminderOutcome.inPast;
    if (!await _reminders.requestPermission()) {
      return ReminderOutcome.permissionDenied;
    }
    await _repository.setReminder(item.id, at);
    return ReminderOutcome.set;
  }

  Future<void> openNotificationSettings() => _reminders.openSettings();

  void _onDaysChanged() => _notify();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.days.removeListener(_onDaysChanged);
    _sync.dispose();
    super.dispose();
  }
}
