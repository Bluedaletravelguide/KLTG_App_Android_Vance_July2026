import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/models/opening_hours.dart';
import 'package:kltheguide/data/models/place.dart';
import 'package:kltheguide/data/repositories/bookmark_repository.dart';
import 'package:kltheguide/data/repositories/trip_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/models/trip_day.dart';

/// Open-now status for the info card.
enum OpenStatus { open, closed }

/// Where to add the place in the trip: an existing day, or a new one.
class TripDayChoice {
  const TripDayChoice.day(int this.index) : isNewDay = false;
  const TripDayChoice.newDay()
      : index = null,
        isNewDay = true;

  final int? index;
  final bool isNewDay;
}

/// The place detail page's state: the place (handed over by the list that
/// opened it; there is no detail endpoint), the gallery position, the
/// saved flag, and adding to the trip.
class PlaceDetailViewModel extends ChangeNotifier {
  PlaceDetailViewModel({
    required this.place,
    required BookmarkRepository bookmarks,
    required TripRepository trips,
    AnalyticsService? analytics,
    DateTime Function()? clock,
  })  : _bookmarks = bookmarks,
        _trips = trips,
        _analytics = analytics,
        _clock = clock ?? DateTime.now,
        openingHours = OpeningHours.parse(place.hours);

  final Place place;
  final BookmarkRepository _bookmarks;
  final TripRepository _trips;
  final AnalyticsService? _analytics;
  final DateTime Function() _clock;
  bool _disposed = false;

  /// Null when the hours text can't be read reliably: no status shown.
  final OpeningHours? openingHours;

  bool _isSaved = false;
  bool _isSaving = false;
  int _imageIndex = 0;

  bool get isSaved => _isSaved;
  bool get isSaving => _isSaving;

  /// The photo showing in the gallery (0-based).
  int get imageIndex => _imageIndex;

  /// "Open now" / "Closed", or null when the hours can't be read.
  OpenStatus? get openStatus {
    final hours = openingHours;
    if (hours == null) return null;
    return hours.isOpenAt(OpeningHours.klNow(_clock()))
        ? OpenStatus.open
        : OpenStatus.closed;
  }

  /// The trip's days (for the day picker); up to date after [init].
  ValueListenable<List<TripDay>> get tripDays => _trips.days;

  bool dayHasPlace(TripDay day) => TripRepository.dayHasPlace(day, place);

  /// Logs the view and reads the saved flag and the trip.
  Future<void> init() async {
    _analytics?.logPlaceView(
        placeId: place.id, name: place.title, category: place.category);
    final saved = await _bookmarks.isSaved(place);
    await _trips.load();
    if (_disposed) return;
    _isSaved = saved;
    notifyListeners();
  }

  void showImage(int index) {
    if (index == _imageIndex) return;
    _imageIndex = index;
    notifyListeners();
  }

  /// Saves or un-saves the place; returns the new state.
  Future<bool> toggleSaved() async {
    if (_isSaving) return _isSaved;
    final target = !_isSaved;
    _isSaved = target; // the icon flips at once
    _isSaving = true;
    notifyListeners();
    try {
      await _bookmarks.setSaved(place, saved: target);
      _analytics?.logPlaceSave(
        placeId: place.id,
        name: place.title,
        category: place.category,
        saved: target,
      );
    } catch (e) {
      debugPrint('PlaceDetailViewModel: could not save: $e');
      _isSaved = !target;
    }
    _isSaving = false;
    if (!_disposed) notifyListeners();
    return _isSaved;
  }

  /// Adds the place to the chosen day; a place already in that day is not
  /// added again.
  Future<TripAddResult> addToTrip(TripDayChoice choice) async {
    final result = await _trips.addPlace(place, dayIndex: choice.index);
    _analytics?.logAddToTrip(
      placeId: place.id,
      name: place.title,
      category: place.category,
      day: result.dayLabel,
      added: result.added,
    );
    return result;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
