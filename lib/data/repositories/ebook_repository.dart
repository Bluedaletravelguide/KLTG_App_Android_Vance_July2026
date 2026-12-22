import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/ebook_item.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// E-books by category (`appEbook`). Cache-first: see
/// [ResponseCache.cacheFirst].
class EbookRepository {
  EbookRepository({required ApiClient apiClient, required ResponseCache cache})
      : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  /// KL The Guide's own category.
  static const klTheGuideCategory = 'kltg';

  static const ebooksMaxAge = Duration(days: 1);

  /// The books in [category], in the server's order.
  Stream<Result<List<EbookItem>>> watchEbooks(String category) =>
      _cache.cacheFirst(
        key: 'ebooks_$category',
        maxAge: ebooksMaxAge,
        fetch: () => _api.post({'appEbook': 'true', 'category': category}),
        parse: (json) => EbookItem.parseList(json, category: category),
      );

  /// The newest readable KL The Guide e-book, or null when there is none.
  ///
  /// The API has no date, so "newest" is the first readable item in the
  /// server's order (`ORDER BY ebook_name DESC`, i.e. the highest volume
  /// or year when names follow "KL The Guide 2026" style).
  Stream<Result<EbookItem?>> watchLatestKlTheGuide() =>
      watchEbooks(klTheGuideCategory).map(
        (result) => result.map((items) {
          for (final item in items) {
            if (item.canRead) return item;
          }
          return null;
        }),
      );
}
