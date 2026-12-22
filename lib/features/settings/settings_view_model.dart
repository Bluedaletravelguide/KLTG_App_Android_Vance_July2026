import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/repositories/device_settings_repository.dart';

/// The Settings page's switches. Same storage and effects as the old
/// settings page (see [DeviceSettingsRepository]).
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required DeviceSettingsRepository settings})
      : _settings = settings;

  final DeviceSettingsRepository _settings;
  bool _disposed = false;

  bool _loaded = false;
  bool _promoPopups = true;
  bool _pushNotifications = true;

  /// The switches are disabled until the saved values are read.
  bool get loaded => _loaded;
  bool get promoPopups => _promoPopups;
  bool get pushNotifications => _pushNotifications;

  Future<void> load() async {
    final values = await Future.wait([
      _settings.promoPopups(),
      _settings.pushNotifications(),
    ]);
    _promoPopups = values[0];
    _pushNotifications = values[1];
    _loaded = true;
    _notify();
  }

  Future<void> setPromoPopups(bool value) async {
    _promoPopups = value;
    _notify();
    await _settings.setPromoPopups(value);
  }

  Future<void> setPushNotifications(bool value) async {
    _pushNotifications = value;
    _notify();
    await _settings.setPushNotifications(value);
  }

  /// False when the region needs no privacy choices.
  Future<bool> showPrivacyOptions() => _settings.showPrivacyOptions();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
