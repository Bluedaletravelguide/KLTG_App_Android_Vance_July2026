import 'dart:convert';

import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/blog_feed_page.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';

/// Blog posts from the KL The Guide Blogger blog.
///
/// Replaces `_fetchBlogPage` in `blog_page.dart`.
class BlogRepository {
  BlogRepository({
    required ApiClient apiClient,
    required ResponseCache cache,
  })  : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  static const _blogId = '1732826187557117921';

  // Passed at build time: --dart-define=BLOGGER_API_KEY=...
  static const _apiKey = String.fromEnvironment('BLOGGER_API_KEY');

  /// One page of posts; pass the previous page's `nextPageToken` as
  /// [pageToken] for the next one. Cached for offline use.
  Future<Result<BlogFeedPage>> getPage({
    String? pageToken,
    int maxResults = 10,
  }) async {
    final result = await _cache.readThrough<JsonMap>(
      // Same keys as the old _fetchBlogPage, so its saved content is reused.
      key: pageToken == null ? 'blog_page1' : 'blog_page_$pageToken',
      fetch: () async {
        final uri = postsUri(pageToken: pageToken, maxResults: maxResults);
        final result = await _api.getJson(uri);
        return result.map((decoded) => jsonObject(decoded, 'Blogger API'));
      },
      encode: jsonEncode,
      decode: (raw) => jsonObject(jsonDecode(raw), 'Saved blog page'),
    );
    return result.map(BlogFeedPage.fromJson);
  }

  /// The Blogger API request for one page of posts (with their images).
  static Uri postsUri({String? pageToken, int maxResults = 10}) => Uri.https(
        'www.googleapis.com',
        '/blogger/v3/blogs/$_blogId/posts',
        {
          'key': _apiKey,
          'maxResults': '$maxResults',
          if (pageToken != null) 'pageToken': pageToken,
          'fetchImages': 'true',
        },
      );
}
