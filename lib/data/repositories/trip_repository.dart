import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/models/place.dart';
import 'package:kltheguide/models/trip_day.dart';
import 'package:kltheguide/models/trip_item.dart';
import 'package:kltheguide/services/trip_planner_service.dart';

/// What [TripRepository.addPlace] did.
class TripAddResult {
  const TripAddResult({required this.dayLabel, required this.added});

  /// "Day 2".
  final String dayLabel;

  /// False when the place was already in that day (nothing changed).
  final bool added;
}

/// An item taken out of the trip, with where it was, for undo.
class RemovedTripItem {
  const RemovedTripItem({
    required this.dayIndex,
    required this.index,
    required this.item,
  });

  final int dayIndex;
  final int index;
  final TripItem item;
}

/// The trip itinerary, for view models.
///
/// Storage is still [TripPlannerService] (SharedPreferences `trip_days`, the
/// same format as before, so saved trips carry over): the old pages and
/// the Maps page use it directly, and every change from anywhere shows up
/// in [days] at once. Items are found by [TripItem.id].
class TripRepository {
  /// The days, kept up to date (after [load]).
  ValueListenable<List<TripDay>> get days => TripPlannerService.days;

  Future<void> load() => TripPlannerService.ensureLoaded();

  /// Adds [place] to day [dayIndex], or to a new day when null. A place
  /// already in that day is not added twice.
  Future<TripAddResult> addPlace(Place place, {int? dayIndex}) =>
      addItem(tripItemOf(place), dayIndex: dayIndex);

  /// Adds [item] (a place, or an event) to day [dayIndex], or to a new day
  /// when null. The same item is not added twice to one day.
  Future<TripAddResult> addItem(TripItem item, {int? dayIndex}) async {
    await load();
    final index = dayIndex ?? (await addDay());
    final added = await TripPlannerService.addItem(index, item);
    return TripAddResult(
      dayLabel: TripPlannerService.days.value[index].label,
      added: added,
    );
  }

  /// Adds an empty day at the end; returns its index.
  Future<int> addDay() async {
    await TripPlannerService.addDay();
    return TripPlannerService.days.value.length - 1;
  }

  /// Removes day [dayIndex] and its items; later days are renumbered.
  Future<void> removeDay(int dayIndex) => _update((days) {
        if (dayIndex < 0 || dayIndex >= days.length) return null;
        return [...days]..removeAt(dayIndex);
      });

  /// Moves item [from] to position [to] within day [dayIndex] ([to] counts
  /// positions after the item is taken out).
  Future<void> reorderItem(int dayIndex, int from, int to) => _update((days) {
        if (dayIndex < 0 || dayIndex >= days.length) return null;
        final items = [...days[dayIndex].items];
        if (from < 0 || from >= items.length) return null;
        final item = items.removeAt(from);
        items.insert(to.clamp(0, items.length), item);
        return _withDay(days, dayIndex, items);
      });

  /// Moves item [itemId] to the end of day [toDay]. False (nothing changes)
  /// when that day already has the same place.
  Future<bool> moveItem(String itemId, int toDay) async {
    var moved = false;
    await _update((days) {
      final at = _find(days, itemId);
      if (at == null || toDay < 0 || toDay >= days.length) return null;
      final (dayIndex, index) = at;
      if (dayIndex == toDay) return null;
      final item = days[dayIndex].items[index];
      if (days[toDay].items.any((i) => i.dedupeKey == item.dedupeKey)) {
        return null;
      }
      moved = true;
      final from = [...days[dayIndex].items]..removeAt(index);
      return _withDay(
        _withDay(days, dayIndex, from),
        toDay,
        [...days[toDay].items, item],
      );
    });
    return moved;
  }

  /// Takes item [itemId] out of the trip; null if it isn't there.
  Future<RemovedTripItem?> removeItem(String itemId) async {
    RemovedTripItem? removed;
    await _update((days) {
      final at = _find(days, itemId);
      if (at == null) return null;
      final (dayIndex, index) = at;
      final items = [...days[dayIndex].items];
      removed = RemovedTripItem(
        dayIndex: dayIndex,
        index: index,
        item: items.removeAt(index),
      );
      return _withDay(days, dayIndex, items);
    });
    return removed;
  }

  /// Puts [removed] back where it was (or at the end of that day). Does
  /// nothing if the day is gone or the place was added there again.
  Future<void> restoreItem(RemovedTripItem removed) => _update((days) {
        if (removed.dayIndex >= days.length) return null;
        final items = [...days[removed.dayIndex].items];
        if (items.any((i) => i.dedupeKey == removed.item.dedupeKey)) {
          return null;
        }
        items.insert(removed.index.clamp(0, items.length), removed.item);
        return _withDay(days, removed.dayIndex, items);
      });

  /// Sets or (with null) clears the estimated cost, in MYR.
  Future<void> setCost(String itemId, double? cost) =>
      _updateItem(itemId, (i) => i.copyWith(estimatedCost: cost));

  /// Sets or (with null) clears the reminder.
  Future<void> setReminder(String itemId, DateTime? at) =>
      _updateItem(itemId, (i) => i.copyWith(reminderAt: at));

  /// Whether [place] is already in [day].
  static bool dayHasPlace(TripDay day, Place place) {
    final key = tripItemOf(place).dedupeKey;
    return day.items.any((i) => i.dedupeKey == key);
  }

  /// Whether [item] is already in [day].
  static bool dayHasItem(TripDay day, TripItem item) =>
      day.items.any((i) => i.dedupeKey == item.dedupeKey);

  static TripItem tripItemOf(Place place) => TripItem(
        title: place.title,
        imageUrl: place.image,
        category: place.category,
        description: place.content,
        address: place.address,
        mapsUrl: place.mapsUri?.toString() ?? '',
        hours: place.hours,
        contact: place.phone,
        website: place.website,
      );

  Future<void> _updateItem(String itemId, TripItem Function(TripItem) change) =>
      _update((days) {
        final at = _find(days, itemId);
        if (at == null) return null;
        final (dayIndex, index) = at;
        final items = [...days[dayIndex].items];
        items[index] = change(items[index]);
        return _withDay(days, dayIndex, items);
      });

  /// Applies [change] to the loaded days and saves; [change] returns null
  /// to leave everything as it is.
  Future<void> _update(
    List<TripDay>? Function(List<TripDay> days) change,
  ) async {
    await load();
    final updated = change(TripPlannerService.days.value);
    if (updated != null) await TripPlannerService.replaceDays(updated);
  }

  static (int, int)? _find(List<TripDay> days, String itemId) {
    for (var d = 0; d < days.length; d++) {
      final i = days[d].items.indexWhere((item) => item.id == itemId);
      if (i >= 0) return (d, i);
    }
    return null;
  }

  static List<TripDay> _withDay(
    List<TripDay> days,
    int index,
    List<TripItem> items,
  ) =>
      [
        for (var d = 0; d < days.length; d++)
          d == index ? TripDay(label: days[d].label, items: items) : days[d],
      ];
}
