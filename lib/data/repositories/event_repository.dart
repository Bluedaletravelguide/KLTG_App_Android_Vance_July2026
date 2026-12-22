import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/kl_event.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// Events in the city. Cache-first: see [ResponseCache.cacheFirst].
///
/// * Weekly free events for members (`appWeeklyEvents`, needs the member
///   token; 401 for guests) and their public count
///   (`appWeeklyEventsCount`), shown on Home and the All events page.
/// * The older `fetch_events` list (this month onwards, date only). No
///   longer shown on Home; kept until the old pages go.
class EventRepository {
  EventRepository({required ApiClient apiClient, required ResponseCache cache})
      : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  /// Events are added a few times a month; half a day is fresh enough.
  static const eventsMaxAge = Duration(hours: 12);

  /// Weekly events are posted once a week (Thursdays); a few hours keeps
  /// late additions showing up.
  static const weeklyMaxAge = Duration(hours: 6);

  /// This week's free events (members only), sorted by start time.
  /// Includes events that have already ended: filter with
  /// [WeeklyEvent.hasEnded].
  Stream<Result<List<WeeklyEvent>>> watchWeeklyEvents() => _cache.cacheFirst(
        key: 'app_weekly_events',
        maxAge: weeklyMaxAge,
        fetch: () => _api.post({'appWeeklyEvents': '1'}),
        parse: WeeklyEvent.parseList,
      );

  /// How many free events there are this week (public, for the guest
  /// card).
  Stream<Result<int>> watchWeeklyEventsCount() => _cache.cacheFirst(
        key: 'app_weekly_events_count',
        maxAge: weeklyMaxAge,
        fetch: () => _api.post({'appWeeklyEventsCount': '1'}),
        parse: WeeklyEvent.parseCount,
      );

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
