import 'package:kltheguide/core/json.dart';

/// A free event for members (`appWeeklyEvents` API action), posted on the
/// website each week.
///
/// Times are the city's wall-clock times as the server sends them
/// (`YYYY-MM-DD HH:MM[:SS]`), kept as plain DateTimes: compare them with
/// `BrandConfig.cityNow()`, not `DateTime.now()`.
class WeeklyEvent {
  const WeeklyEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    this.imageThumb = '',
    this.posterCredit = '',
    required this.venue,
    required this.locationUrl,
    required this.lat,
    required this.lng,
    required this.category,
    required this.startAt,
    required this.endAt,
  });

  final String id;
  final String title;
  final String description;

  /// The full poster's URL (any aspect ratio, full of text: never crop
  /// it); empty when there is none.
  final String image;

  /// A small version of the poster, for thumbnails and blurred
  /// backgrounds; empty when the server sent none.
  final String imageThumb;

  /// Who made the poster ("Poster: ..."); empty when not given.
  final String posterCredit;

  /// The small poster, or the full one when there is no small one.
  String get thumbUrl => imageThumb.isNotEmpty ? imageThumb : image;

  /// The full poster, or the small one when there is no full one.
  String get posterUrl => image.isNotEmpty ? image : imageThumb;

  bool get hasPoster => posterUrl.isNotEmpty;
  final String venue;

  /// A maps link for the venue; empty when there is none.
  final String locationUrl;
  final double? lat;
  final double? lng;
  final String category;
  final DateTime startAt;

  /// Null when the server sent none.
  final DateTime? endAt;

  /// True when the server sent a date with no time (00:00 and no end).
  bool get isDateOnly =>
      endAt == null && startAt.hour == 0 && startAt.minute == 0;

  /// When the event stops being listed: its end, or (with no end) the end
  /// of its start day.
  DateTime get listedUntil =>
      endAt ??
      DateTime(startAt.year, startAt.month, startAt.day)
          .add(const Duration(days: 1));

  bool hasEnded(DateTime cityNow) => !listedUntil.isAfter(cityNow);

  /// The day the event starts on (midnight).
  DateTime get day => DateTime(startAt.year, startAt.month, startAt.day);

  bool get hasCoordinates => lat != null && lng != null;

  /// Where "Open in Maps" goes: the venue link, else the coordinates, else
  /// null (no button).
  Uri? get mapsUri {
    if (locationUrl.isNotEmpty) {
      final uri = Uri.tryParse(locationUrl);
      if (uri != null && uri.hasScheme) return uri;
    }
    if (hasCoordinates) {
      return Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '$lat,$lng',
      });
    }
    return null;
  }

  /// Parses one row, or null when it has no title or no valid start time.
  static WeeklyEvent? tryParse(JsonMap json) {
    final title = jsonString(json, 'title').trim();
    final start = parseTime(json['start_at']);
    if (title.isEmpty || start == null) return null;
    final end = parseTime(json['end_at']);
    return WeeklyEvent(
      id: jsonString(json, 'id').trim(),
      title: title,
      description: jsonString(json, 'description').trim(),
      image: jsonString(json, 'image').trim(),
      imageThumb: jsonString(json, 'image_thumb').trim(),
      posterCredit: jsonString(json, 'poster_credit').trim(),
      venue: jsonString(json, 'venue').trim(),
      locationUrl: jsonString(json, 'location_url').trim(),
      lat: _coordinate(json['lat'], 90),
      lng: _coordinate(json['lng'], 180),
      category: jsonString(json, 'category').trim(),
      startAt: start,
      // An end before the start is a data error: ignore it.
      endAt: end != null && end.isAfter(start) ? end : null,
    );
  }

  /// Parses the response: a bare list, or an object holding it under
  /// `events` / `data`. Bad rows are dropped; sorted by start time.
  static List<WeeklyEvent> parseList(Object? decoded) {
    final Object? list = switch (decoded) {
      List() => decoded,
      Map() => decoded['events'] ?? decoded['data'],
      _ => null,
    };
    if (list is! List) {
      throw const FormatException('appWeeklyEvents: unexpected shape');
    }
    return jsonObjectList(list).map(tryParse).whereType<WeeklyEvent>().toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  /// `appWeeklyEventsCount`: `{count}`.
  static int parseCount(Object? decoded) {
    if (decoded is Map) {
      final count = int.tryParse('${decoded['count'] ?? ''}'.trim());
      if (count != null && count >= 0) return count;
    }
    throw const FormatException('appWeeklyEventsCount: unexpected shape');
  }

  /// `2026-12-20 19:00:00` (or ISO with `T`) as a plain wall-clock time;
  /// null for empty, zero or invalid values. A time-zone suffix is
  /// dropped: the server sends city times.
  static DateTime? parseTime(Object? value) {
    var s = '${value ?? ''}'.trim();
    if (s.isEmpty || s.startsWith('0000')) return null;
    s = s.replaceFirst(RegExp(r'(Z|[+-]\d{2}:?\d{2})$'), '');
    final t = DateTime.tryParse(s);
    if (t == null) return null;
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  static double? _coordinate(Object? value, double max) {
    final v = double.tryParse('${value ?? ''}'.trim());
    if (v == null || v.isNaN || v.abs() > max) return null;
    // 0,0 is in the ocean: an unset value.
    if (v == 0) return null;
    return v;
  }
}
