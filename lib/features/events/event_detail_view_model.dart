import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/data/repositories/trip_repository.dart';
import 'package:kltheguide/features/place/place_detail_view_model.dart';
import 'package:kltheguide/models/trip_day.dart';
import 'package:kltheguide/models/trip_item.dart';

/// The event detail page's state: the event (handed over by the list) and
/// adding it to My Trip.
class EventDetailViewModel extends ChangeNotifier {
  EventDetailViewModel({
    required this.event,
    required TripRepository trips,
    required this.whenText,
  }) : _trips = trips;

  final WeeklyEvent event;
  final TripRepository _trips;

  /// "Sat 20 Dec · 7:00 PM – 9:00 PM", stored with the trip item.
  final String whenText;

  ValueListenable<List<TripDay>> get tripDays => _trips.days;

  Future<void> init() => _trips.load();

  /// The trip entry for this event: the start time as its scheduled time
  /// (days in My Trip have no dates, so the user picks the day).
  TripItem get tripItem => TripItem(
        title: event.title,
        imageUrl: event.thumbUrl,
        category: event.category.isEmpty ? 'Event' : event.category,
        description: event.description,
        address: event.venue,
        mapsUrl: event.mapsUri?.toString() ?? '',
        hours: whenText,
        scheduledMinutes: event.isDateOnly
            ? null
            : event.startAt.hour * 60 + event.startAt.minute,
      );

  bool dayHasEvent(TripDay day) => TripRepository.dayHasItem(day, tripItem);

  Future<TripAddResult> addToTrip(TripDayChoice choice) =>
      _trips.addItem(tripItem, dayIndex: choice.index);
}
