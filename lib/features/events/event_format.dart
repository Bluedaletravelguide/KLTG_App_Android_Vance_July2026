import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:kltheguide/data/models/weekly_event.dart';
import 'package:kltheguide/generated/l10n.dart';

/// Date and time texts for events ("Today · 7:00 PM", "Sat 20 Dec").
/// [now] is the city's current time (`BrandConfig.cityNow()`).
class EventFormat {
  EventFormat(BuildContext context, this.now)
      : _s = S.of(context),
        _locale = Localizations.localeOf(context).toLanguageTag();

  final DateTime now;
  final S _s;
  final String _locale;

  DateTime get _today => DateTime(now.year, now.month, now.day);

  /// "Today", "Tomorrow", or the short weekday ("Sat").
  String shortDay(DateTime day) => switch (_daysFromToday(day)) {
        0 => _s.eventsToday,
        1 => _s.eventsTomorrow,
        _ => DateFormat.E(_locale).format(day),
      };

  /// List headings: "Today", "Tomorrow", "Sat 20 Dec".
  String dayHeading(DateTime day) => switch (_daysFromToday(day)) {
        0 => _s.eventsToday,
        1 => _s.eventsTomorrow,
        _ => DateFormat('EEE d MMM', _locale).format(day),
      };

  /// Whether [event] starts today (city time).
  bool isToday(WeeklyEvent event) => _daysFromToday(event.day) == 0;

  /// Card chip, in capitals: "TONIGHT · 7 PM" (today, from 5 PM),
  /// "TODAY · 10 AM", "TOMORROW · 9 AM", "SAT · 9:30 AM"; date-only events
  /// show the day alone.
  String chip(WeeklyEvent event) {
    final days = _daysFromToday(event.day);
    final evening = !event.isDateOnly && event.startAt.hour >= 17;
    final day = switch (days) {
      0 when evening => _s.eventsTonight,
      0 => _s.eventsToday,
      1 => _s.eventsTomorrow,
      _ => DateFormat.E(_locale).format(event.day),
    };
    final label = event.isDateOnly ? day : '$day · ${shortTime(event.startAt)}';
    return label.toUpperCase();
  }

  /// "7 PM", or "7:30 PM" when not on the hour (24-hour locales: "19",
  /// "19:30").
  String shortTime(DateTime t) => t.minute == 0
      ? DateFormat.j(_locale).format(t)
      : DateFormat.jm(_locale).format(t);

  /// "7:00 PM".
  String time(DateTime t) => DateFormat.jm(_locale).format(t);

  /// "7:00 PM – 9:00 PM" (end on another day: with its date).
  String timeRange(WeeklyEvent event) {
    if (event.isDateOnly) return _s.eventsAllDay;
    final end = event.endAt;
    if (end == null) return time(event.startAt);
    final sameDay = DateTime(end.year, end.month, end.day) == event.day;
    final endText = sameDay
        ? time(end)
        : '${DateFormat('EEE d MMM', _locale).format(end)}, ${time(end)}';
    return '${time(event.startAt)} – $endText';
  }

  /// "Saturday, 20 December".
  String longDate(DateTime day) =>
      DateFormat('EEEE, d MMMM', _locale).format(day);

  /// Whole days between [day] and today (UTC dates: no DST surprises).
  int _daysFromToday(DateTime day) => DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(_today.year, _today.month, _today.day))
      .inDays;
}
