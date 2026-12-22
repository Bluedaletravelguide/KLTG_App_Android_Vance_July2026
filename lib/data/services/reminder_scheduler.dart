import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kltheguide/data/services/local_notifications.dart';
import 'package:kltheguide/generated/l10n.dart';
import 'package:timezone/timezone.dart' as tz;

/// One trip reminder: a local notification for a trip item.
@immutable
class TripReminder {
  const TripReminder({
    required this.itemId,
    required this.at,
    required this.title,
    required this.dayLabel,
  });

  /// The trip item ([TripItem.id]).
  final String itemId;
  final DateTime at;

  /// The place's name: the notification's title.
  final String title;

  /// "Day 2", for the notification's text.
  final String dayLabel;

  /// The notification id: a stable 31-bit hash (FNV-1a) of [itemId], so
  /// the same item always replaces or cancels its own notification.
  int get notificationId => notificationIdFor(itemId);

  static int notificationIdFor(String itemId) {
    var hash = 0x811c9dc5;
    for (final unit in itemId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

  @override
  bool operator ==(Object other) =>
      other is TripReminder &&
      other.itemId == itemId &&
      other.at == at &&
      other.title == title &&
      other.dayLabel == dayLabel;

  @override
  int get hashCode => Object.hash(itemId, at, title, dayLabel);
}

/// Schedules trip reminders as local notifications.
abstract interface class ReminderScheduler {
  /// Asks for notification permission (only when the user sets a
  /// reminder); true when notifications are allowed.
  Future<bool> requestPermission();

  /// Opens the system's notification settings for the app.
  Future<void> openSettings();

  /// Schedules [reminder], replacing any earlier one for the same item.
  Future<void> schedule(TripReminder reminder);

  Future<void> cancel(String itemId);

  /// Makes the scheduled reminders exactly [reminders] (at launch: after an
  /// update, or anything missed while the app was closed).
  Future<void> replaceAll(Iterable<TripReminder> reminders);
}

/// [ReminderScheduler] with flutter_local_notifications.
///
/// Inexact scheduling only (`inexactAllowWhileIdle`): Android may deliver a
/// reminder a few minutes late, and the app needs no exact-alarm
/// permission. Times are passed as UTC instants, so no time-zone database
/// is needed. The plugin is set up on first use, without asking for
/// permission ([requestPermission] does that).
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? LocalNotifications.plugin;

  final FlutterLocalNotificationsPlugin _plugin;

  /// Marks our notifications among the pending ones.
  static const _payloadPrefix = 'trip:';

  /// Shared with push notifications: see [LocalNotifications].
  Future<void> _init() => LocalNotifications.ensureInitialized();

  @override
  Future<bool> requestPermission() async {
    await _init();
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return await _plugin
                .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin>()
                ?.requestNotificationsPermission() ??
            false;
      case TargetPlatform.iOS:
        return await _plugin
                .resolvePlatformSpecificImplementation<
                    IOSFlutterLocalNotificationsPlugin>()
                ?.requestPermissions(alert: true, sound: true) ??
            false;
      default:
        return false;
    }
  }

  @override
  Future<void> openSettings() async {
    await _init();
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> schedule(TripReminder reminder) async {
    await _init();
    if (!reminder.at.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: reminder.notificationId,
      scheduledDate: tz.TZDateTime.from(reminder.at.toUtc(), tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'trip_reminders',
          _text((s) => s.tripReminderChannel, 'Trip reminders'),
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: reminder.title,
      body: _text(
        (s) => s.tripReminderBody(reminder.dayLabel),
        'On your trip plan: ${reminder.dayLabel}',
      ),
      payload: '$_payloadPrefix${reminder.itemId}',
    );
  }

  @override
  Future<void> cancel(String itemId) async {
    await _init();
    await _plugin.cancel(id: TripReminder.notificationIdFor(itemId));
  }

  @override
  Future<void> replaceAll(Iterable<TripReminder> reminders) async {
    await _init();
    final wanted = {for (final r in reminders) r.notificationId};
    for (final pending in await _plugin.pendingNotificationRequests()) {
      final ours = pending.payload?.startsWith(_payloadPrefix) ?? false;
      if (ours && !wanted.contains(pending.id)) {
        await _plugin.cancel(id: pending.id);
      }
    }
    for (final reminder in reminders) {
      await schedule(reminder);
    }
  }

  /// The text in the app's language; [fallback] before translations load.
  static String _text(String Function(S s) pick, String fallback) {
    try {
      return pick(S.current);
    } catch (_) {
      return fallback;
    }
  }
}
