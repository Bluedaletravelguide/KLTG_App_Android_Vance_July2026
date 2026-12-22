import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/services/push_messaging_service.dart';
import 'package:kltheguide/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Push notification state: the Settings toggle, the system permission and
/// the `weekly_events` topic subscription.
///
/// The device is subscribed only while all three hold: a member is signed
/// in ([setMember]), the Settings push toggle is on, and the system allows
/// notifications. Anything else unsubscribes it; guests are never
/// subscribed.
class PushRepository {
  PushRepository({required PushMessagingService service}) : _service = service;

  final PushMessagingService _service;

  bool _member = false;

  /// What the device was last subscribed as; null until the first sync of
  /// this launch (then the topic is set either way, to fix any leftover
  /// subscription).
  bool? _subscribed;

  /// Syncs run one after another.
  Future<void> _queue = Future.value();

  /// A topic call can wait for a connection; don't hold later syncs up.
  static const _topicTimeout = Duration(seconds: 20);

  static const _askedEventsPromptKey = 'push_events_prompt_asked';

  PushMessagingService get service => _service;

  /// The Settings toggle (on by default; same key as before).
  Future<bool> isEnabled() => PreferencesService.getPushNotificationsEnabled();

  /// Saves the Settings toggle. Turning it on asks for the system
  /// permission (the user just asked for notifications); then syncs.
  Future<void> setEnabled(bool value) async {
    await PreferencesService.setPushNotificationsEnabled(value);
    if (value) await _service.requestPermission();
    await sync();
  }

  /// Tells whether a member is signed in, then syncs.
  Future<void> setMember(bool member) {
    _member = member;
    return sync();
  }

  Future<bool> isPermissionGranted() => _service.isPermissionGranted();

  /// Shows the system prompt (if it still can), then syncs. True when
  /// notifications are allowed.
  Future<bool> requestPermission() async {
    final granted = await _service.requestPermission();
    await sync();
    return granted;
  }

  /// Whether the "Get alerts when new free events are posted?" question
  /// should be shown: never asked, toggle on, and not yet allowed.
  Future<bool> shouldAskForEventAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_askedEventsPromptKey) ?? false) return false;
    if (!await isEnabled()) return false;
    return !await _service.isPermissionGranted();
  }

  Future<void> markAskedForEventAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_askedEventsPromptKey, true);
  }

  /// Subscribes or unsubscribes the topic to match the current state.
  Future<void> sync() => _queue = _queue.then((_) => _sync());

  Future<void> _sync() async {
    try {
      final want =
          _member && await isEnabled() && await _service.isPermissionGranted();
      if (want == _subscribed) return;
      if (want) {
        await _service
            .subscribe(PushMessagingService.weeklyEventsTopic)
            .timeout(_topicTimeout);
      } else {
        await _service
            .unsubscribe(PushMessagingService.weeklyEventsTopic)
            .timeout(_topicTimeout);
      }
      _subscribed = want;
    } catch (e) {
      // Offline or no Play services: tried again at the next sync.
      debugPrint('PushRepository: topic sync failed: $e');
    }
  }
}
