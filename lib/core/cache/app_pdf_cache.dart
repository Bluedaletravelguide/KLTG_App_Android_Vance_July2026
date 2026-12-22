import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Disk cache for e-book PDFs opened in the PDF viewer, kept apart from the
/// image cache ([AppImageCache]) so browsing images never evicts a book.
///
/// E-books are large but get re-read, so few files are kept for longer.
class AppPdfCache {
  AppPdfCache._();

  static const String key = 'kltgPdfCache';
  static const Duration stalePeriod = Duration(days: 30);
  static const int maxObjects = 10;

  static final CacheManager instance = CacheManager(Config(
    key,
    stalePeriod: stalePeriod,
    maxNrOfCacheObjects: maxObjects,
  ));
}
