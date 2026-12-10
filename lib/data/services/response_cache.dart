import 'dart:async';
import 'dart:convert';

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
///
/// [cacheFirst] is the other strategy: saved content first, then the
/// network. See its documentation.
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

  /// Cache-first loading: emits the saved value at once (if there is one
  /// younger than [maxAge]), then fetches from the network, saves the
  /// response and emits the fresh value. The stream then closes.
  ///
  /// * Network fails, saved value shown: nothing more is emitted (the saved
  ///   value stays, no error) and [isServingCachedContent] turns true.
  /// * Network fails, nothing saved (or older than [maxAge]): emits
  ///   [fallback]'s value if given (built-in default content), otherwise
  ///   the error.
  ///
  /// [fetch] returns the decoded JSON response and [parse] turns it into a
  /// [T]. The raw JSON is what gets saved, and saved content goes through
  /// [parse] again when read, so models need no `toJson`. A response that
  /// [parse] rejects is treated as a network failure and not saved; saved
  /// content it rejects is ignored.
  ///
  /// Entries are stored as `cache_cf_<key>`, apart from [readThrough]'s.
  ///
  /// In a repository:
  ///
  /// ```dart
  /// Stream<Result<List<Voucher>>> watchVouchers() => _cache.cacheFirst(
  ///       key: 'fetch_vouchers',
  ///       maxAge: const Duration(days: 1),
  ///       fetch: () => _api.post({'fetch_vouchers': 'true'}),
  ///       parse: (json) => jsonObjectList(json).map(Voucher.fromJson).toList(),
  ///     );
  /// ```
  Stream<Result<T>> cacheFirst<T>({
    required String key,
    required Future<Result<Object?>> Function() fetch,
    required T Function(Object? json) parse,
    required Duration maxAge,
    T Function()? fallback,
  }) async* {
    final storageKey = '$_cacheFirstPrefix$key';
    var emittedCached = false;

    final saved = await _readEntry(storageKey, maxAge);
    if (saved != null) {
      final cached = Result<Object?>.ok(saved).map(parse);
      if (cached is Ok<T>) {
        emittedCached = true;
        yield cached;
      }
    }

    final Result<T> fresh;
    switch (await fetch()) {
      case Ok(:final value):
        fresh = Result<Object?>.ok(value).map(parse);
        if (fresh is Ok<T>) unawaited(_writeEntry(storageKey, value));
      case Error(:final error):
        fresh = Result.error(error);
    }

    switch (fresh) {
      case Ok():
        isServingCachedContent.value = false;
        yield fresh;
      case Error(:final error):
        if (emittedCached) {
          isServingCachedContent.value = true;
          debugPrint('ResponseCache: "$key" kept saved content: $error');
        } else if (fallback != null) {
          debugPrint('ResponseCache: "$key" using built-in fallback: $error');
          yield Result.ok(fallback());
        } else {
          yield fresh;
        }
    }
  }

  void dispose() => isServingCachedContent.dispose();

  static const _cacheFirstPrefix = 'cf_';

  /// [cacheFirst] entries: `{"savedAt": <ms since epoch>, "data": <json>}`.
  Future<void> _writeEntry(String key, Object? json) => _write(
        key,
        () => jsonEncode({
          'savedAt': DateTime.now().millisecondsSinceEpoch,
          'data': json,
        }),
      );

  /// The saved JSON for [key], or null if missing, unreadable or older than
  /// [maxAge].
  Future<Object?> _readEntry(String key, Duration maxAge) async {
    final raw = await _read(key);
    if (raw == null) return null;
    try {
      final entry = jsonDecode(raw);
      if (entry is! Map) return null;
      final savedAt = entry['savedAt'];
      if (savedAt is! int) return null;
      final age = DateTime.now()
          .difference(DateTime.fromMillisecondsSinceEpoch(savedAt));
      if (age > maxAge || age.isNegative) return null;
      return entry['data'];
    } on FormatException {
      return null;
    }
  }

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
