import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the member's auth token in the platform's secure storage (Android
/// Keystore-backed storage, iOS Keychain).
///
/// Never throws: a storage failure is logged and treated as "no token", so a
/// broken keystore downgrades the user to guest instead of crashing.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<String?> read() async {
    try {
      final token = await _storage.read(key: _key);
      return (token == null || token.isEmpty) ? null : token;
    } on Exception catch (e) {
      debugPrint('TokenStorage.read failed: $e');
      return null;
    }
  }

  Future<void> save(String token) async {
    try {
      await _storage.write(key: _key, value: token);
    } on Exception catch (e) {
      debugPrint('TokenStorage.save failed: $e');
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on Exception catch (e) {
      debugPrint('TokenStorage.clear failed: $e');
    }
  }
}
