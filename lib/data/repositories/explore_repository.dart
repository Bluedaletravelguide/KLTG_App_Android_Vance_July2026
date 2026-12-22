import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/explore_item.dart';
import 'package:kltheguide/data/repositories/blog_repository.dart';
import 'package:kltheguide/data/repositories/content_repository.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// One answer for an Explore source: its items, and whether they are
/// saved content (the network has not answered, or failed).
class ExploreFeed {
  const ExploreFeed(this.items, {required this.isSaved});

  final List<ExploreItem> items;

  /// True for saved content: shown at once while the network loads, and
  /// kept (the stream's last value) when the network fails.
  final bool isSaved;
}

/// Explore's data: the CMS listings behind each tab and chip, the KL
/// Highlights cards and the latest blog posts.
///
/// Everything is cache-first ([ResponseCache.cacheFirst], max age
/// [maxAge]): saved content at once, then the network's. Each stream
/// closes after its last value. With no network, a stream whose last value
/// has [ExploreFeed.isSaved] means "offline, showing saved content".
class ExploreRepository {
  ExploreRepository({
    required ApiClient apiClient,
    required ResponseCache cache,
    required ContentRepository content,
  })  : _api = apiClient,
        _cache = cache,
        _content = content;

  final ApiClient _api;
  final ResponseCache _cache;
  final ContentRepository _content;

  static const maxAge = Duration(days: 1);

  /// How many blog posts the Blog tab shows.
  static const blogPostCount = 20;

  /// Listings for a CMS [action] (`appStay_top`, `appExploreKL_NL`, ...),
  /// narrowed to [category] for the actions that take one.
  Stream<Result<ExploreFeed>> watchListings(String action, {String? category}) =>
      _watch(
        key: 'explore_${category == null ? action : '${action}_$category'}',
        fetch: () => _api.post({
          action: 'true',
          if (category != null) 'category': category,
        }),
        parse: ExploreItem.parseListings,
      );

  /// The three KL Highlights cards (`appHomeHighlights`, shared with Home).
  /// Never fails, and never counts as saved content: [ContentRepository]
  /// falls back to built-in images, and the cards' titles and pages are
  /// built in, so there is nothing stale to warn about.
  Stream<Result<ExploreFeed>> watchHighlights() =>
      _content.watchHomeHighlights().map((result) => result.map((images) =>
          ExploreFeed(ExploreItem.highlightsFrom(images), isSaved: false)));

  /// The latest [blogPostCount] blog posts.
  Stream<Result<ExploreFeed>> watchBlogPosts() => _watch(
        key: 'explore_blog',
        fetch: () => _api.getJson(
            BlogRepository.postsUri(maxResults: blogPostCount)),
        parse: ExploreItem.parseBlogPosts,
      );

  /// [ResponseCache.cacheFirst], with each value marked saved or fresh:
  /// a value emitted before [fetch] succeeded is the saved one.
  Stream<Result<ExploreFeed>> _watch({
    required String key,
    required Future<Result<Object?>> Function() fetch,
    required List<ExploreItem> Function(Object? json) parse,
  }) {
    var fetched = false;
    return _cache
        .cacheFirst<List<ExploreItem>>(
          key: key,
          maxAge: maxAge,
          fetch: () async {
            final result = await fetch();
            fetched = result is Ok;
            return result;
          },
          parse: parse,
        )
        .map((result) =>
            result.map((items) => ExploreFeed(items, isSaved: !fetched)));
  }
}
