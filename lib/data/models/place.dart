import 'package:kltheguide/core/address.dart';
import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/models/listing_item.dart';

/// A place as the CMS lists it (Explore, search, ...). There is no detail
/// endpoint: lists hand a whole [Place] to the detail page.
class Place {
  const Place({
    required this.title,
    this.images = const [],
    this.content = '',
    this.content2 = '',
    this.location = '',
    this.locationUrl = '',
    this.hours = '',
    this.phone = '',
    this.website = '',
    this.category = '',
    this.subCategory = '',
  });

  final String title;

  /// Photo URLs, first is the cover. Usually one: the CMS sends one image.
  final List<String> images;
  final String content;
  final String content2;

  /// Full address as the CMS sends it.
  final String location;

  /// A maps link for the place, when the CMS has one.
  final String locationUrl;

  /// Opening hours as free text ("9:00 AM - 10:00 PM daily").
  final String hours;

  /// One or more numbers, as free text ("03-1234 5678 / 012-345 6789").
  final String phone;
  final String website;

  /// Stable English category ("Stay", "Beyond KL", ...), as the trip
  /// planner and search store it.
  final String category;

  /// Display label of the sub-category ("Hotels", "Street Food"), in the
  /// app language; empty when unknown.
  final String subCategory;

  /// Identifies the place across saves and trips: there is no server id.
  String get id => '${category.toLowerCase()}|${title.trim().toLowerCase()}';

  String get image => images.isEmpty ? '' : images.first;

  /// The area part of [location] ("Bukit Bintang"), or ''.
  String get area => shortLocationOf(location);

  /// Hero chip: "Sub-category · Area", leaving out what is unknown.
  String get chipLabel => [
        if (subCategory.isNotEmpty) subCategory else if (category.isNotEmpty) category,
        if (area.isNotEmpty) area,
      ].join(' · ');

  /// [hours] with one line per range. The CMS separates ranges with '/'
  /// ("9am-5pm / Sat 10am-2pm"); "24/7" stays as it is.
  String get hoursText => hours
      .split(RegExp(r'\s+/\s*|\s*/\s+|(?<=\D)/|/(?=\D)'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join('\n');

  /// Each phone number on its own ('/', ',' or ';' separate them).
  List<String> get phoneNumbers => phone
      .split(RegExp(r'[/,;\n]'))
      .map((n) => n.trim())
      .where((n) => RegExp(r'\d').hasMatch(n))
      .toList();

  /// [website] as a link (https added when missing), or null.
  Uri? get websiteUri {
    final w = website.trim();
    if (w.isEmpty) return null;
    final uri = Uri.tryParse(w.contains('://') ? w : 'https://$w');
    return (uri != null && uri.host.isNotEmpty) ? uri : null;
  }

  /// The address to show: [location], unless it is really a link.
  String get address => _isLink(location) ? '' : location.trim();

  /// "Open in Maps": [locationUrl], else a link sent as [location], else a
  /// Google Maps search for the name and address. Null with nothing to go on.
  Uri? get mapsUri {
    for (final candidate in [locationUrl, location]) {
      if (_isLink(candidate)) {
        final uri = Uri.tryParse(candidate.trim());
        if (uri != null && uri.host.isNotEmpty) return uri;
      }
    }
    if (address.isEmpty) return null;
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${title.trim()}, $address',
    });
  }

  static bool _isLink(String text) {
    final t = text.trim().toLowerCase();
    return t.startsWith('http://') || t.startsWith('https://');
  }

  /// From the old list model (search results), whose category labels are
  /// the same stable English ones.
  factory Place.fromListingItem(ListingItem item, {required String category}) =>
      Place(
        title: item.title,
        images: [if (item.imageUrl.isNotEmpty) item.imageUrl],
        content: item.description,
        location: item.address,
        locationUrl: item.mapsUrl,
        hours: item.hours,
        phone: item.contact,
        website: item.website,
        category: category,
      );

  JsonMap toJson() => {
        'title': title,
        'images': images,
        'content': content,
        'content2': content2,
        'location': location,
        'locationUrl': locationUrl,
        'hours': hours,
        'phone': phone,
        'website': website,
        'category': category,
        'subCategory': subCategory,
      };

  factory Place.fromJson(JsonMap json) => Place(
        title: jsonString(json, 'title'),
        images: [
          for (final i in (json['images'] is List ? json['images'] as List : const []))
            // Saved places store images as {url} too (see BookmarkRepository).
            if (i is String && i.isNotEmpty)
              i
            else if (i is Map && '${i['url'] ?? ''}'.isNotEmpty)
              '${i['url']}',
        ],
        content: jsonString(json, 'content'),
        content2: jsonString(json, 'content2'),
        location: jsonString(json, 'location'),
        locationUrl: jsonString(json, 'locationUrl'),
        hours: jsonString(json, 'hours'),
        phone: jsonString(json, 'phone'),
        website: jsonString(json, 'website'),
        category: jsonString(json, 'category'),
        subCategory: jsonString(json, 'subCategory'),
      );
}
