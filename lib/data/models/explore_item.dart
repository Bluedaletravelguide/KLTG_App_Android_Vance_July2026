import 'package:kltheguide/core/address.dart';
import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/data/models/place.dart';

export 'package:kltheguide/core/address.dart' show shortLocationOf;

/// What an [ExploreItem] opens when tapped.
enum ExploreItemKind {
  /// A CMS listing: opens the place detail page.
  place,

  /// A KL Highlights page (`/highlights-<index>`).
  highlight,

  /// A blog post: opens the article page.
  blogPost,
}

/// One card in Explore's photo grid.
class ExploreItem {
  const ExploreItem({
    required this.kind,
    required this.title,
    required this.image,
    this.content = '',
    this.location = '',
    this.locationUrl = '',
    this.hours = '',
    this.phone = '',
    this.website = '',
    this.highlightKey,
    this.published,
    this.article,
  });

  final ExploreItemKind kind;
  final String title;
  final String image;
  final String content;

  /// Full address as the CMS sends it.
  final String location;
  final String locationUrl;
  final String hours;
  final String phone;
  final String website;

  /// For [ExploreItemKind.highlight]: `glance`, `getaround` or `traveltips`.
  final String? highlightKey;

  /// For [ExploreItemKind.blogPost]: publication date.
  final DateTime? published;

  /// For [ExploreItemKind.blogPost]: the raw Blogger post, as the article
  /// page takes it.
  final JsonMap? article;

  /// The area part of [location] ("Bukit Bintang"), or '' if none.
  String get shortLocation => shortLocationOf(location);

  /// This listing as a [Place] for the detail page. [category] is the
  /// stable English category, [subCategory] the label shown on the card.
  Place toPlace({required String category, String subCategory = ''}) =>
      Place(
        title: title,
        images: [if (image.isNotEmpty) image],
        content: content,
        location: location,
        locationUrl: locationUrl,
        hours: hours,
        phone: phone,
        website: website,
        category: category,
        subCategory: subCategory,
      );

  /// The highlight keys in page order: `/highlights-<index>`.
  static const highlightKeys = ['glance', 'getaround', 'traveltips'];

  /// Index of [highlightKey] in [highlightKeys] (its route number).
  int get highlightIndex => highlightKeys.indexOf(highlightKey ?? '');

  /// Parses a CMS listing response, dropping rows without a title or image
  /// (the backend sometimes sends empty placeholder rows). A response that
  /// is not a list (some handlers answer `{}` or `null` when a category has
  /// no rows) is an empty list.
  static List<ExploreItem> parseListings(Object? json) => [
        for (final e in jsonObjectList(json))
          if (_isValidListing(e))
            ExploreItem(
              kind: ExploreItemKind.place,
              title: jsonString(e, 'title').trim(),
              image: jsonString(e, 'image'),
              content: jsonString(e, 'content'),
              location: jsonString(e, 'location'),
              locationUrl: jsonString(e, 'locationurl'),
              hours: jsonString(e, 'hours'),
              phone: jsonString(e, 'phone'),
              website: jsonString(e, 'website'),
            ),
      ];

  static bool _isValidListing(JsonMap e) {
    final title = jsonString(e, 'title').trim();
    final image = jsonString(e, 'image');
    return title.isNotEmpty && image.isNotEmpty && !image.endsWith('/');
  }

  /// The three KL Highlights cards from `{key: imageUrl}`. Titles are
  /// localised by the page (from [highlightKey]).
  static List<ExploreItem> highlightsFrom(Map<String, String> images) => [
        for (final key in highlightKeys)
          ExploreItem(
            kind: ExploreItemKind.highlight,
            title: key,
            image: images[key] ?? '',
            highlightKey: key,
          ),
      ];

  /// Parses a Blogger `posts` response (`{items: [...]}`).
  static List<ExploreItem> parseBlogPosts(Object? json) {
    final items = jsonObject(json, 'Blogger API')['items'];
    return [
      for (final post in jsonObjectList(items))
        if (jsonString(post, 'title').trim().isNotEmpty)
          ExploreItem(
            kind: ExploreItemKind.blogPost,
            title: jsonString(post, 'title').trim(),
            image: _firstImage(post),
            published: DateTime.tryParse(jsonString(post, 'published')),
            article: post,
          ),
    ];
  }

  static String _firstImage(JsonMap post) {
    final images = post['images'];
    if (images is List && images.isNotEmpty && images.first is Map) {
      return ((images.first as Map)['url'] ?? '').toString();
    }
    return '';
  }
}
