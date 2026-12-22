import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// The one disk cache for every network image in the app
/// (CachedNetworkImage / CachedNetworkImageProvider, map tiles included).
///
/// Capped so it can't grow without limit: at most [maxObjects] files, and a
/// file not used for [stalePeriod] is removed at the next cleanup.
/// Pass [instance] as `cacheManager:` everywhere; don't create other image
/// cache managers.
class AppImageCache {
  AppImageCache._();

  static const String key = 'kltgImageCache';
  static const Duration stalePeriod = Duration(days: 7);
  static const int maxObjects = 200;

  /// An [ImageCacheManager] too, so `maxWidthDiskCache` / `maxHeightDiskCache`
  /// work if ever used (they need it). Note that disk resizing keeps the
  /// original file *and* adds a re-encoded PNG copy, so it does not save disk
  /// space; prefer `memCacheWidth`.
  static final CacheManager instance = _KltgImageCacheManager();

  /// Widest landscape image (width / height) that [coverCacheWidth] still
  /// decodes sharply when it is cropped to fill a box.
  static const double _maxCoverAspect = 2.0;

  /// `memCacheWidth` for an image shown with `BoxFit.cover` in a box of
  /// [width] × [height] logical pixels.
  ///
  /// Only a width is given (giving both distorts the image). For a wide
  /// image in a narrow or square box, cover scales by height, so the decoded
  /// width must be height × aspect: covering aspects up to 2:1 keeps it sharp.
  static int coverCacheWidth(
    BuildContext context, {
    required double width,
    required double height,
  }) {
    final logical = math.max(width, height * _maxCoverAspect);
    return math.max(
        1, (logical * MediaQuery.devicePixelRatioOf(context)).round());
  }
}

class _KltgImageCacheManager extends CacheManager with ImageCacheManager {
  _KltgImageCacheManager()
      : super(Config(
          AppImageCache.key,
          stalePeriod: AppImageCache.stalePeriod,
          maxNrOfCacheObjects: AppImageCache.maxObjects,
        ));
}
