import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One-off removal of flutter_cache_manager's default cache
/// (`libCachedImageData`), which held every image and PDF before the app
/// moved to its own capped caches (AppImageCache, AppPdfCache). Nothing uses
/// [DefaultCacheManager] any more, so its files would otherwise stay on disk.
class LegacyCacheCleanup {
  LegacyCacheCleanup._();

  static const String _migratedKey = 'image_cache_migrated_v1';

  /// Runs at most once per install; best effort: any error is ignored and
  /// the flag stays unset, so the next launch tries again.
  static Future<void> run() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_migratedKey) ?? false) return;
      await DefaultCacheManager().emptyCache();
      await prefs.setBool(_migratedKey, true);
    } catch (e) {
      debugPrint('LegacyCacheCleanup: skipped ($e)');
    }
  }
}
