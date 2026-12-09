import 'dart:convert';

import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/models/nearby_place.dart';

/// Places and listings: the CMS listing actions behind Explore KL, Stay,
/// Shop, Spa, Medical Tourism, Beyond KL, eBooks and search, plus the
/// "near me" lookup.
///
/// Replaces `fetchList` and `fetchNearbyPlaces` in `services/api_service.dart`.
class PlaceRepository {
  PlaceRepository({
    required ApiClient apiClient,
    required ResponseCache cache,
  })  : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  /// Listings for a CMS [action] such as `appShop` or `appStay_top`,
  /// optionally narrowed to a [category]. Rows without a title or image are
  /// dropped. Cached for offline use.
  Future<Result<List<JsonMap>>> getListings(String action, {String? category}) {
    return _cache.readThrough<List<JsonMap>>(
      // Same keys as the old fetchList, so its saved content is reused.
      key: category != null ? 'v2_${action}_$category' : 'v2_$action',
      fetch: () async {
        final result = await _api.post({
          action: 'true',
          if (category != null) 'category': category,
        });
        return result.map(
            (decoded) => jsonObjectList(decoded).where(_isValidEntry).toList());
      },
      encode: jsonEncode,
      decode: (raw) => jsonObjectList(jsonDecode(raw)),
    );
  }

  /// Places within [radiusKm] of ([lat], [lng]), nearest first. [category]
  /// is a `NearMeQuery` category key, or '' for all. Not cached: the answer
  /// depends on where the user is standing.
  Future<Result<NearbyPlacesResult>> getNearbyPlaces({
    required double lat,
    required double lng,
    String category = '',
    double radiusKm = 5,
    int limit = 20,
  }) async {
    final result = await _api.post({
      'appNearbyPlaces': '1',
      'lat': lat.toString(),
      'lng': lng.toString(),
      'category': category,
      'radius_km': radiusKm.toString(),
      'limit': limit.toString(),
    }, timeout: const Duration(seconds: 20));
    return result.map((decoded) =>
        NearbyPlacesResult.fromJson(jsonObject(decoded, 'appNearbyPlaces')));
  }

  // Filters out empty or placeholder CMS rows (for example an image path with
  // no filename), which the backend sometimes returns alongside real data.
  static bool _isValidEntry(JsonMap item) {
    final title = jsonString(item, 'title');
    final image = jsonString(item, 'image');
    return title.isNotEmpty && image.isNotEmpty && !image.endsWith('/');
  }
}
