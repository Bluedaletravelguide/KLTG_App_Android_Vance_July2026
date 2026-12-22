import 'package:kltheguide/data/repositories/push_repository.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:kltheguide/services/ad_coordinator.dart';
import 'package:kltheguide/services/consent_manager.dart';
import 'package:kltheguide/services/preferences_service.dart';

/// The app settings kept on this device, for the profile's Settings
/// section. Same storage and effects as the old settings page:
/// [PreferencesService] keys, push notifications ([PushRepository]: the
/// FCM `weekly_events` topic), and the Google UMP
/// privacy form. (Language, theme and accent colour stay with `MyApp`.)
class DeviceSettingsRepository {
  const DeviceSettingsRepository({
    AnalyticsService? analytics,
    PushRepository? push,
  })  : _analytics = analytics,
        _push = push;

  final AnalyticsService? _analytics;
  final PushRepository? _push;

  Future<bool> promoPopups() => PreferencesService.getShowPromoPopups();

  Future<void> setPromoPopups(bool value) =>
      PreferencesService.setShowPromoPopups(value);

  Future<bool> pushNotifications() =>
      PreferencesService.getPushNotificationsEnabled();

  /// Saves the choice. On: asks for the notification permission, then
  /// subscribes a signed-in member to the weekly events topic. Off:
  /// unsubscribes.
  Future<void> setPushNotifications(bool value) async {
    final push = _push;
    if (push == null) {
      await PreferencesService.setPushNotificationsEnabled(value);
    } else {
      await push.setEnabled(value);
    }
  }

  /// Shows the UMP privacy options form (ad consent). False when the
  /// region needs none. A changed choice is applied to ads and analytics.
  Future<bool> showPrivacyOptions() async {
    final shown = await ConsentManager.showPrivacyOptionsForm();
    if (shown) {
      await AdCoordinator.instance.onConsentChanged();
      await _analytics?.applyConsent();
    }
    return shown;
  }
}
