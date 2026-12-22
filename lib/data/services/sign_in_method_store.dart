import 'package:flutter/foundation.dart';
import 'package:kltheguide/data/services/analytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers how the member last signed in on this device (Google, Apple,
/// email), for the profile. The server doesn't say: every app account is
/// stored with `signup_source = 'app'`.
class SignInMethodStore {
  static const _key = 'auth_sign_in_method';

  Future<AuthMethod?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_key);
      return AuthMethod.values.where((m) => m.name == value).firstOrNull;
    } on Exception catch (e) {
      debugPrint('SignInMethodStore.read failed: $e');
      return null;
    }
  }

  /// Saves [method]; null forgets it (sign-out).
  Future<void> write(AuthMethod? method) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (method == null) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, method.name);
      }
    } on Exception catch (e) {
      debugPrint('SignInMethodStore.write failed: $e');
    }
  }
}
