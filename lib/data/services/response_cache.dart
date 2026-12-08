import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kltheguide/core/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Read-through offline cache for API responses, backed by
/// [SharedPreferences]. The `Result`-based successor of
/// `services/cache_service.dart`.
///
/// [readThrough] always tries the network first. On success the value is
/// saved and returned. On failure the last saved value for the key is
/// returned instead, and [isServingCachedContent] turns true so the UI can
/// show a "showing saved content" banner. If nothing was ever saved, the
/// original error is returned.
///
/// Storage keys are the same as `CacheService`'s (`cache_<key>`), so content
/// the old pages saved is also available offline to the new repositories.
class ResponseCache {
  ResponseCache({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  static const _prefix = 'cache_';

  final Future<SharedPreferences> Function() _preferences;

  /// True while the most recent [readThrough] answered from saved content.
  final ValueNotifier<bool> isServingCachedContent = ValueNotifier(false);

  Future<Result<T>> readThrough<T>({
    required String key,
    required Future<Result<T>> Function() fetch,
    required String Function(T value) encode,
    required T Function(String raw) decode,
  }) async {
    final result = await fetch();
    switch (result) {
      case Ok(:final value):
        isServingCachedContent.value = false;
        unawaited(_write(key, () => encode(value)));
        return result;
      case Error():
        final raw = await _read(key);
        if (raw == null) return result;
        try {
          final saved = decode(raw);
          isServingCachedContent.value = true;
          return Result.ok(saved);
        } catch (_) {
          // Saved content is unreadable (for example from an older format):
          // report the network error rather than crash.
          return result;
        }
    }
  }

  void dispose() => isServingCachedContent.dispose();

  Future<void> _write(String key, String Function() encode) async {
    try {
      final prefs = await _preferences();
      await prefs.setString('$_prefix$key', encode());
    } catch (e) {
      debugPrint('ResponseCache: could not save "$key": $e');
    }
  }

  Future<String?> _read(String key) async {
    try {
      final prefs = await _preferences();
      return prefs.getString('$_prefix$key');
    } catch (_) {
      return null;
    }
  }
}
