import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/kl_event.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// Events in Kuala Lumpur (`fetch_events`: this month onwards, plus next
/// January). Cache-first: see [ResponseCache.cacheFirst].
class EventRepository {
  EventRepository({required ApiClient apiClient, required ResponseCache cache})
      : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  /// Events are added a few times a month; half a day is fresh enough.
  static const eventsMaxAge = Duration(hours: 12);

  /// All upcoming events, sorted by date.
  Stream<Result<List<KlEvent>>> watchEvents() => _cache.cacheFirst(
        key: 'events',
        maxAge: eventsMaxAge,
        fetch: () => _api.post({'fetch_events': 'true'}),
        parse: KlEvent.parseList,
      );

  /// The events from [today] to 6 days after it (inclusive), sorted by
  /// date. A rolling week rather than the calendar week, so the list isn't
  /// nearly empty on a Sunday.
  static List<KlEvent> thisWeek(List<KlEvent> events, DateTime today) {
    final start = DateTime(today.year, today.month, today.day);
    final end = start.add(const Duration(days: 7));
    return events
        .where((e) => !e.date.isBefore(start) && e.date.isBefore(end))
        .toList();
  }
}
