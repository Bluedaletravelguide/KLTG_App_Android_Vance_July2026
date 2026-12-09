import 'package:kltheguide/core/json.dart';

/// One page of posts from the Blogger API.
class BlogFeedPage {
  const BlogFeedPage({required this.posts, this.nextPageToken});

  /// Raw Blogger post objects (`title`, `content`, `published`, `url`, ...).
  final List<JsonMap> posts;

  /// Token for the following page; null on the last page.
  final String? nextPageToken;

  factory BlogFeedPage.fromJson(JsonMap json) => BlogFeedPage(
        posts: (json['items'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList(),
        nextPageToken: json['nextPageToken'] as String?,
      );
}
