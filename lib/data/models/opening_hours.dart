/// Opening hours that are the same every day: one time range, or open
/// all day. Built by [OpeningHours.parse] only from text simple enough to
/// read reliably; anything else gives null, and no open/closed status is
/// shown.
class OpeningHours {
  const OpeningHours.range(this.opensAt, this.closesAt) : allDay = false;
  const OpeningHours.allDay()
      : opensAt = 0,
        closesAt = 0,
        allDay = true;

  /// Minutes after midnight.
  final int opensAt;

  /// Minutes after midnight; at or before [opensAt] when the place closes
  /// after midnight (0 is midnight).
  final int closesAt;
  final bool allDay;

  static const _time =
      r'(\d{1,2})(?:[:.](\d{2}))?\s*([ap])\.?\s*m\.?';
  static final _range = RegExp(
    '^$_time\\s*(?:-|to|until)\\s*$_time\$',
    caseSensitive: false,
  );
  static final _everyDay = RegExp(
    r'^(?:open\s+)?(?:daily|every\s*day)\s*[:,]?\s*|\s*[,(]?\s*(?:daily|every\s*day)\s*\)?$',
    caseSensitive: false,
  );
  static final _allDay = RegExp(
    r'^(?:open\s+)?24\s*(?:hours|hrs|h)(?:\s+(?:daily|every\s*day))?$|^24\s*/\s*7$',
    caseSensitive: false,
  );

  /// Reads "9:00 AM - 10:00 PM", "9am – 12am daily", "Daily: 10.00am to
  /// 6.00pm", "Open 24 hours" or "24/7". Times need AM/PM. Several ranges,
  /// days of the week, or any other words give null.
  static OpeningHours? parse(String text) {
    var t = text
        .trim()
        .replaceAll(RegExp(r'[–—−]'), '-')
        .replaceAll(RegExp(r'\s+'), ' ');
    if (t.isEmpty) return null;
    if (_allDay.hasMatch(t)) return const OpeningHours.allDay();

    t = t.replaceAll(_everyDay, '').trim();
    final m = _range.firstMatch(t);
    if (m == null) return null;
    final opens = _minutes(m.group(1)!, m.group(2), m.group(3)!);
    final closes = _minutes(m.group(4)!, m.group(5), m.group(6)!);
    if (opens == null || closes == null || opens == closes) return null;
    return OpeningHours.range(opens, closes);
  }

  static int? _minutes(String hour, String? minute, String amPm) {
    final h = int.parse(hour);
    final min = minute == null ? 0 : int.parse(minute);
    if (h < 1 || h > 12 || min > 59) return null;
    final pm = amPm.toLowerCase() == 'p';
    return ((h % 12) + (pm ? 12 : 0)) * 60 + min;
  }

  /// Whether open at [time] (read as Kuala Lumpur wall-clock time).
  bool isOpenAt(DateTime time) {
    if (allDay) return true;
    final now = time.hour * 60 + time.minute;
    return closesAt > opensAt
        ? now >= opensAt && now < closesAt
        : now >= opensAt || now < closesAt; // closes after midnight
  }

  /// The current time in Kuala Lumpur (UTC+8, no daylight saving).
  static DateTime klNow([DateTime? utcNow]) =>
      (utcNow ?? DateTime.now()).toUtc().add(const Duration(hours: 8));
}
