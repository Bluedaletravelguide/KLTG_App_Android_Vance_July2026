import 'package:kltheguide/generated/l10n.dart';

/// Part of the day, for Home's greeting.
enum DayPeriod {
  /// 05:00–11:59
  morning,

  /// 12:00–16:59
  afternoon,

  /// 17:00–20:59
  evening,

  /// 21:00–04:59
  night;

  static DayPeriod of(DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 12) return morning;
    if (h >= 12 && h < 17) return afternoon;
    if (h >= 17 && h < 21) return evening;
    return night;
  }
}

/// "Good morning, Aisyah" in the app language; guests get a generic name
/// ("Good morning, traveller").
String homeGreeting(S s, DayPeriod period, {String? firstName}) {
  final greeting = switch (period) {
    DayPeriod.morning => s.greetingMorning,
    DayPeriod.afternoon => s.greetingAfternoon,
    DayPeriod.evening => s.greetingEvening,
    DayPeriod.night => s.greetingNight,
  };
  final name = firstName?.trim() ?? '';
  return s.greetingWithName(
      greeting, name.isEmpty ? s.greetingGuestName : name);
}
