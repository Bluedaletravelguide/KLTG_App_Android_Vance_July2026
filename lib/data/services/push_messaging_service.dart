import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kltheguide/core/config/brand_config.dart';
import 'package:kltheguide/data/services/local_notifications.dart';
import 'package:kltheguide/firebase_options.dart';

/// A push notification the user tapped, or one that arrived while the app
/// was open.
@immutable
class PushMessage {
  const PushMessage({
    required this.data,
    this.title,
    this.body,
    this.shownInApp = false,
  });

  /// The FCM `data` (for example `{type: weekly_events}`).
  final Map<String, String> data;
  final String? title;
  final String? body;

  /// True for a tap on a notification the app showed while open (it was
  /// already reported on [PushMessagingService.received]).
  final bool shownInApp;

  String? get type => data['type'];

  bool get isWeeklyEvents => type == PushMessagingService.weeklyEventsType;
}

/// Push notifications with Firebase Cloud Messaging.
///
/// * Topics: the website sends one message a week to [weeklyEventsTopic].
/// * While the app is open, FCM shows nothing itself, so messages are shown
///   with flutter_local_notifications on [channelId].
/// * Taps (app in background, killed, or open) come out of [opened] and
///   [initialOpened].
abstract interface class PushMessagingService {
  static const weeklyEventsTopic = 'weekly_events';
  static const weeklyEventsType = 'weekly_events';

  /// Android notification channel for these pushes (also FCM's default
  /// channel: see AndroidManifest.xml).
  static const channelId = 'weekly_events';

  /// Sets up listeners and the notification channel. Asks nothing.
  Future<void> init();

  /// Whether the system allows this app's notifications (Android 12 and
  /// below: always, unless turned off in system settings).
  Future<bool> isPermissionGranted();

  /// Shows the system prompt (Android 13+, iOS) when it can still be
  /// shown; true when notifications are allowed afterwards.
  Future<bool> requestPermission();

  Future<void> subscribe(String topic);

  Future<void> unsubscribe(String topic);

  /// Messages the user tapped while the app was running or in the
  /// background.
  Stream<PushMessage> get opened;

  /// Messages that arrived while the app was open (already shown).
  Stream<PushMessage> get received;

  /// The tapped message that launched the app; null otherwise. Answers
  /// once.
  Future<PushMessage?> initialOpened();
}

/// Background (or killed) message handler: FCM shows messages that have a
/// `notification` part itself; data-only ones are shown here so they are
/// not lost. Registered in `main()` before `runApp`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (message.notification != null) return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FcmPushMessagingService.showLocal(FcmPushMessagingService._of(message));
}

/// [PushMessagingService] with firebase_messaging.
class FcmPushMessagingService implements PushMessagingService {
  FcmPushMessagingService({FirebaseMessaging? messaging})
      : _messagingOverride = messaging;

  final FirebaseMessaging? _messagingOverride;
  FirebaseMessaging get _messaging =>
      _messagingOverride ?? FirebaseMessaging.instance;

  final StreamController<PushMessage> _opened =
      StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> _received =
      StreamController<PushMessage>.broadcast();
  final List<StreamSubscription<Object?>> _subs = [];
  Future<void>? _ready;
  bool _initialTaken = false;

  /// Prefix of local-notification payloads made from pushes (trip
  /// reminders use `trip:`).
  static const _payloadPrefix = 'push:';

  @override
  Stream<PushMessage> get opened => _opened.stream;

  @override
  Stream<PushMessage> get received => _received.stream;

  @override
  Future<void> init() => _ready ??= _init();

  Future<void> _init() async {
    try {
      await LocalNotifications.ensureInitialized();
      await LocalNotifications.plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
      // iOS: the app shows foreground messages itself (below).
      await _messaging.setForegroundNotificationPresentationOptions(
          alert: false, badge: false, sound: false);
    } catch (e) {
      debugPrint('PushMessagingService: setup failed: $e');
    }

    _subs
      ..add(FirebaseMessaging.onMessage.listen((message) {
        final push = _of(message);
        _received.add(push);
        showLocal(push, inApp: true);
      }))
      ..add(FirebaseMessaging.onMessageOpenedApp
          .listen((message) => _opened.add(_of(message))))
      ..add(LocalNotifications.taps.listen((payload) {
        final push = _fromPayload(payload);
        if (push != null) _opened.add(push);
      }));
    // DEBUG ONLY: print the FCM token so it can be used in
    // Firebase Console → Messaging → "Test on device".
    if (kDebugMode) {
      try {
        final token = await _messaging.getToken();
        debugPrint('FCM token: $token');
      } catch (e) {
        debugPrint('FCM token: failed to get ($e)');
      }
      _subs.add(_messaging.onTokenRefresh
          .listen((t) => debugPrint('FCM token (refreshed): $t')));
    }
  }

  @override
  Future<PushMessage?> initialOpened() async {
    await init();
    if (_initialTaken) return null;
    _initialTaken = true;
    try {
      final message = await _messaging.getInitialMessage();
      if (message != null) return _of(message);
    } catch (e) {
      debugPrint('PushMessagingService: initial message failed: $e');
    }
    // A data-only push shown by the background handler.
    return _fromPayload(await LocalNotifications.launchPayload());
  }

  @override
  Future<bool> isPermissionGranted() async {
    try {
      final settings = await _messaging.getNotificationSettings();
      return _allowed(settings.authorizationStatus);
    } catch (e) {
      debugPrint('PushMessagingService: permission check failed: $e');
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      // Android 13+: the POST_NOTIFICATIONS prompt.
      final settings = await _messaging.requestPermission();
      return _allowed(settings.authorizationStatus);
    } catch (e) {
      debugPrint('PushMessagingService: permission request failed: $e');
      return false;
    }
  }

  @override
  @override
  Future<void> subscribe(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('FCM subscribed to $topic');
  }
  @override
  Future<void> unsubscribe(String topic) =>
      _messaging.unsubscribeFromTopic(topic);

  static bool _allowed(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    PushMessagingService.channelId,
    'Free events',
    description: 'New free events each week',
    importance: Importance.high,
  );

  static PushMessage _of(RemoteMessage message) => PushMessage(
        data: {
          for (final e in message.data.entries) e.key: '${e.value}',
        },
        title: message.notification?.title ?? message.data['title']?.toString(),
        body: message.notification?.body ?? message.data['body']?.toString(),
      );

  static PushMessage? _fromPayload(String? payload) {
    if (payload == null || !payload.startsWith(_payloadPrefix)) return null;
    try {
      final decoded = jsonDecode(payload.substring(_payloadPrefix.length));
      if (decoded is! Map) return null;
      return PushMessage(
        data: {
          for (final e in (decoded['data'] as Map? ?? const {}).entries)
            '${e.key}': '${e.value}',
        },
        title: decoded['title'] as String?,
        body: decoded['body'] as String?,
        shownInApp: decoded['inApp'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  /// Shows [push] as a local notification (app open, or a data-only push
  /// in the background). Text defaults for a weekly-events push without
  /// its own.
  static Future<void> showLocal(PushMessage push, {bool inApp = false}) async {
    var title = push.title;
    var body = push.body;
    if ((title == null || title.isEmpty) && push.isWeeklyEvents) {
      title = 'New free events in ${BrandConfig.cityShortName}';
      body ??= 'See what\'s on this week.';
    }
    if (title == null || title.isEmpty) return;
    try {
      await LocalNotifications.ensureInitialized();
      await LocalNotifications.plugin.show(
        id: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: _payloadPrefix +
            jsonEncode({
              'data': push.data,
              'title': title,
              'body': body,
              'inApp': inApp,
            }),
      );
    } catch (e) {
      debugPrint('PushMessagingService: could not show: $e');
    }
  }

  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
  }
}
