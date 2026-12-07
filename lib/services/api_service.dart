import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kltheguide/models/home_banner.dart';
import 'package:kltheguide/models/nearby_place.dart';
import 'package:kltheguide/services/cache_service.dart';

const String kApiUrl = 'https://www.kltheguide.com.my/admin/functions.php';

String _encodeListCache(List<Map<String, dynamic>> value) => jsonEncode(value);
List<Map<String, dynamic>> _decodeListCache(String raw) =>
    (jsonDecode(raw) as List).cast<Map<String, dynamic>>();

Future<List<Map<String, dynamic>>> fetchList(
  String action, {
  String? category,
}) {
  return CacheService.cached<List<Map<String, dynamic>>>(
    key: category != null ? 'v2_${action}_$category' : 'v2_$action',
    encode: _encodeListCache,
    decode: _decodeListCache,
    fetch: () async {
      final body = <String, String>{action: 'true'};
      if (category != null) body['category'] = category;
      final res = await http
          .post(Uri.parse(kApiUrl), body: body)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('API $action failed: ${res.statusCode}');
      }
      final decoded = jsonDecode(res.body);
      if (decoded is! List) return [];
      return decoded.cast<Map<String, dynamic>>().where(_isValidEntry).toList();
    },
  );
}

String field(Map<String, dynamic> item, String key) =>
    (item[key] ?? '').toString();

// Reads a sub-field out of a nested keyed object, e.g. tips['weather']['link'].
String nestedField(Map<String, dynamic> item, String key, String subkey) {
  final nested = item[key];
  if (nested is Map) return (nested[subkey] ?? '').toString();
  return '';
}

// Fetches a single settings-style object keyed by contentkey (as opposed to
// a list of listings) — used for appSiteInfo and the keyed image/link
// content actions (appHomeHighlights, appHighlightsTransport, etc).
Future<Map<String, dynamic>> fetchObject(String action) {
  return CacheService.cached<Map<String, dynamic>>(
    key: action,
    encode: jsonEncode,
    decode: (raw) => (jsonDecode(raw) as Map).cast<String, dynamic>(),
    fetch: () async {
      final res = await http.post(Uri.parse(kApiUrl),
          body: {action: 'true'}).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('API $action failed: ${res.statusCode}');
      }
      final decoded = jsonDecode(res.body);
      if (decoded is Map) return decoded.cast<String, dynamic>();
      if (decoded is List && decoded.isNotEmpty) {
        return (decoded.first as Map).cast<String, dynamic>();
      }
      throw Exception('API $action returned an unexpected shape');
    },
  );
}

// appSiteInfo's backing DB table doesn't exist on the live server (it was
// never migrated), so this is hardcoded from kltheguide.com.my's own About
// Us / Contact pages rather than fetched. Working hours weren't published
// anywhere on the site, so those three fields are left blank until someone
// supplies them.
Future<Map<String, dynamic>> fetchSiteInfo() => Future.value({
      'email': 'enquiry@bluedale.com.my',
      'phone': '+6012-220 0622',
      'whatsapp': '+6012-220 0622',
      'address':
          'No.31-2, Block F2, Level 2, Jalan PJU 1/42a, Dataran Prima, 47301 Petaling Jaya, Selangor',
      'career': 'Exlore New Opportunities with Us',
      'career_url': 'https://whatsapp.com/channel/0029VbE7yFoCXC3IJGPoQj3R',
      'address_map_url':
          'https://www.google.com/maps/search/?api=1&query=No.31-2,+Block+F2,+Level+2,+Jalan+PJU+1/42a,+Dataran+Prima,+47301+Petaling+Jaya,+Selangor',
      'hours_weekday': '9.00am - 6.00pm',
      'hours_saturday': '',
      'hours_sunday': '',
      'tagline': "Your Gateway to Kuala Lumpur's Best Experiences",
      'facebook_url': 'https://www.facebook.com/kltheguide/',
      'instagram_url': 'https://www.instagram.com/kltheguide/',
      'tiktok_url': 'https://www.tiktok.com/@kltheguide',
      'website_url': 'https://www.kltheguide.com.my',
    });

// Fetches a raw list of objects with no title/image filtering — used for
// content that isn't a "listing" (e.g. Travel Buddy Q&A rows).
Future<List<Map<String, dynamic>>> fetchRawList(String action) {
  return CacheService.cached<List<Map<String, dynamic>>>(
    key: action,
    encode: _encodeListCache,
    decode: _decodeListCache,
    fetch: () async {
      final res = await http.post(Uri.parse(kApiUrl),
          body: {action: 'true'}).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw Exception('API $action failed: ${res.statusCode}');
      }
      final decoded = jsonDecode(res.body);
      if (decoded is! List) return [];
      return decoded.cast<Map<String, dynamic>>();
    },
  );
}

// appAdsSettings: app-wide settings (desiredVersion / desiredBuildNumber for
// the update check, admobrandomswitch for interstitial ads). Fetched once
// per session and shared; a failed request is retried on the next call.
Future<Map<String, dynamic>>? _adsSettings;

Future<Map<String, dynamic>> fetchAdsSettings() async {
  final pending = _adsSettings ??= _loadAdsSettings();
  try {
    return await pending;
  } catch (_) {
    if (identical(_adsSettings, pending)) _adsSettings = null;
    rethrow;
  }
}

Future<Map<String, dynamic>> _loadAdsSettings() async {
  final res = await http.post(Uri.parse(kApiUrl),
      body: {'appAdsSettings': 'appAdsSettings'}).timeout(
      const Duration(seconds: 15));
  if (res.statusCode != 200) {
    throw Exception('API appAdsSettings failed: ${res.statusCode}');
  }
  final decoded = jsonDecode(res.body);
  if (decoded is! Map) {
    throw Exception('appAdsSettings returned an unexpected shape');
  }
  return decoded.cast<String, dynamic>();
}

// Home banner carousel slides. Not cached: if the request fails the
// carousel is hidden rather than showing stale banners. Entries without an
// image are dropped.
Future<List<HomeBanner>> fetchHomeBanners() async {
  final res = await http.post(Uri.parse(kApiUrl),
      body: {'appHomeBanners': '1'}).timeout(const Duration(seconds: 15));
  if (res.statusCode != 200) {
    throw Exception('API appHomeBanners failed: ${res.statusCode}');
  }
  final decoded = jsonDecode(res.body);
  if (decoded is! List) return [];
  return decoded
      .whereType<Map>()
      .map((e) => HomeBanner.fromJson(e.cast<String, dynamic>()))
      .where((b) => b.image.isNotEmpty)
      .toList();
}

// Banner impression (clicks: 0) / tap (clicks: 1) for the existing `banner`
// handler. Fire and forget: never throws, never blocks the caller.
void postHomeBannerStat(HomeBanner banner, {required bool clicked}) {
  http
      .post(Uri.parse(kApiUrl), body: {
        'banner': '1',
        'banner_name': banner.name,
        'banner_filename': banner.filename,
        'clicks': clicked ? '1' : '0',
      })
      .timeout(const Duration(seconds: 15))
      .then((_) {}, onError: (_) {});
}

// Sends a Travel Buddy chat message (plus recent conversation history) to
// the Gemini-backed appTravelBuddyAI action and returns {answer, quickReplies}.
// history entries look like {'role': 'user'|'bot', 'text': '...'}.
Future<Map<String, dynamic>> fetchTravelBuddyAI(
  String message,
  List<Map<String, String>> history,
) async {
  final res = await http.post(Uri.parse(kApiUrl), body: {
    'appTravelBuddyAI': 'true',
    'message': message,
    'history': jsonEncode(history),
  }).timeout(const Duration(seconds: 25));
  if (res.statusCode != 200) {
    throw Exception('API appTravelBuddyAI failed: ${res.statusCode}');
  }
  final decoded = jsonDecode(res.body);
  if (decoded is! Map) {
    throw Exception('appTravelBuddyAI returned an unexpected shape');
  }
  final map = decoded.cast<String, dynamic>();
  if (map.containsKey('error')) {
    throw Exception('appTravelBuddyAI error: ${map['error']}');
  }
  return map;
}

// "Near me" search: places within [radiusKm] of (lat, lng), nearest first.
// [category] is a NearMeQuery category key, or '' for all categories. Not
// cached — results depend on where the user is standing.
Future<NearbyPlacesResult> fetchNearbyPlaces({
  required double lat,
  required double lng,
  String category = '',
  double radiusKm = 5,
  int limit = 20,
}) async {
  final res = await http.post(Uri.parse(kApiUrl), body: {
    'appNearbyPlaces': '1',
    'lat': lat.toString(),
    'lng': lng.toString(),
    'category': category,
    'radius_km': radiusKm.toString(),
    'limit': limit.toString(),
  }).timeout(const Duration(seconds: 20));
  if (res.statusCode != 200) {
    throw Exception('API appNearbyPlaces failed: ${res.statusCode}');
  }
  final decoded = jsonDecode(res.body);
  if (decoded is! Map) {
    throw Exception('appNearbyPlaces returned an unexpected shape');
  }
  return NearbyPlacesResult.fromJson(decoded.cast<String, dynamic>());
}

// Strips a human-readable phone string (e.g. "+603-7886 9219") down to a
// dialable tel: URI.
String telUri(String phone) =>
    'tel:${phone.replaceAll(RegExp(r'[^0-9+]'), '')}';

// Strips a human-readable phone string down to a wa.me-compatible number.
String whatsappUri(String phone) =>
    'https://api.whatsapp.com/send?phone=${phone.replaceAll(RegExp(r'[^0-9]'), '')}';

// Filters out empty/placeholder CMS rows (e.g. a row whose image path has
// no filename), which the backend occasionally returns alongside real data.
bool _isValidEntry(Map<String, dynamic> item) {
  final title = field(item, 'title');
  final image = field(item, 'image');
  return title.isNotEmpty && image.isNotEmpty && !image.endsWith('/');
}

class CheckoutResult {
  final bool success;
  final String message;
  const CheckoutResult(this.success, this.message);
}

Future<CheckoutResult> submitOrder({
  required String name,
  required String email,
  required String phone,
  required String address,
  required String state,
  required String postcode,
  required String product,
  required int quantity,
  required double unitPrice,
  required String receiptPath,
}) async {
  const fallback =
      'We could not record your order. Please try again or contact us.';
  try {
    final req = http.MultipartRequest('POST', Uri.parse(kApiUrl))
      ..fields['appBookOrder'] = '1'
      ..fields['name'] = name
      ..fields['email'] = email
      ..fields['phone'] = phone
      ..fields['address'] = address
      ..fields['product'] = product
      ..fields['quantity'] = quantity.toString()
      ..fields['unit_price'] = unitPrice.toStringAsFixed(2)
      ..files.add(await http.MultipartFile.fromPath('receipt', receiptPath));

    final streamed = await req.send().timeout(const Duration(seconds: 60));
    final res = await http.Response.fromStream(streamed);
    final json = jsonDecode(res.body) as Map<String, dynamic>;

    return CheckoutResult(
      res.statusCode == 200 && json['success'] == true,
      json['message']?.toString() ?? fallback,
    );
  } catch (_) {
    return const CheckoutResult(false, fallback);
  }
}
