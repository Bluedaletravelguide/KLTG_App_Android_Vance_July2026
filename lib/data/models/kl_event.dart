/// An event in Kuala Lumpur (`fetch_events` API action).
///
/// The server only stores a date (day / month / year columns), no time.
class KlEvent {
  const KlEvent({
    required this.title,
    required this.content,
    required this.location,
    required this.image,
    required this.date,
  });

  final String title;
  final String content;
  final String location;

  /// Full image URL; empty when the event has none.
  final String image;

  /// The event's day (local, midnight).
  final DateTime date;

  /// Parses one `fetch_events` row, or returns null if its date is missing
  /// or invalid (such an event can't be placed in a week).
  static KlEvent? tryParse(Map<String, dynamic> json) {
    final day = int.tryParse('${json['event_day'] ?? ''}'.trim());
    final month = int.tryParse('${json['event_month'] ?? ''}'.trim());
    final year = int.tryParse('${json['event_year'] ?? ''}'.trim());
    if (day == null || month == null || year == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final date = DateTime(year, month, day);
    // DateTime rolls 31 Feb over into March: reject instead.
    if (date.month != month) return null;

    final image = '${json['event_image'] ?? ''}'.trim();
    return KlEvent(
      title: '${json['event_title'] ?? ''}'.trim(),
      content: '${json['event_content'] ?? ''}'.trim(),
      location: '${json['event_location'] ?? ''}'.trim(),
      // The server prefixes the folder even when the file name is empty.
      image: image.endsWith('/') ? '' : image,
      date: date,
    );
  }

  /// Parses the `fetch_events` list, dropping rows without a valid date or
  /// title, sorted by date.
  static List<KlEvent> parseList(Object? decoded) {
    if (decoded is! List) {
      throw const FormatException('fetch_events returned an unexpected shape');
    }
    return decoded
        .whereType<Map>()
        .map((e) => tryParse(e.cast<String, dynamic>()))
        .whereType<KlEvent>()
        .where((e) => e.title.isNotEmpty)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }
}
