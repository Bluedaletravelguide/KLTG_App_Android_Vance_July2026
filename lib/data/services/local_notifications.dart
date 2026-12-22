import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The one set-up of flutter_local_notifications, shared by trip reminders
/// (`LocalReminderScheduler`) and push notifications shown while the app
/// is open (`PushMessagingService`).
///
/// The plugin is a singleton and a second `initialize` call replaces the
/// tap callback, so everything initializes through [ensureInitialized] and
/// reads taps from [taps].
abstract final class LocalNotifications {
  static final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void>? _ready;
  static final StreamController<String?> _taps =
      StreamController<String?>.broadcast();

  /// Payloads of notifications tapped while the app is running (or in the
  /// background). For a tap that launched the app, see [launchPayload].
  static Stream<String?> get taps => _taps.stream;

  static const InitializationSettings _settings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/launcher_icon'),
    // Permission is asked separately, at a useful moment.
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
    ),
  );

  /// Sets the plugin up once; no permission is asked.
  static Future<void> ensureInitialized() => _ready ??= plugin
          .initialize(
        settings: _settings,
        onDidReceiveNotificationResponse: (response) =>
            _taps.add(response.payload),
      )
          .then((_) {}, onError: (Object e) {
        debugPrint('LocalNotifications: initialize failed: $e');
      });

  /// The payload of the local notification whose tap launched the app;
  /// null if the app was launched another way.
  static Future<String?> launchPayload() async {
    await ensureInitialized();
    try {
      final details = await plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp ?? false) {
        return details!.notificationResponse?.payload;
      }
    } catch (e) {
      debugPrint('LocalNotifications: launch details failed: $e');
    }
    return null;
  }
}
