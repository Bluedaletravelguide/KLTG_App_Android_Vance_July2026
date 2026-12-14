import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/content_fallbacks.dart';
import 'package:kltheguide/data/models/travel_tip.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/models/home_banner.dart';

/// Company and home-screen content: site info (contact details, socials),
/// the keyed image/link content (home highlights and recommendations,
/// transport, travel tips) and the home banner carousel with its
/// impression/tap statistics.
///
/// The keyed content is cache-first (`ResponseCache.cacheFirst`, max age
/// [contentMaxAge]): saved content at once, then the server's. With no
/// saved content and no network, [ContentFallbacks] is emitted instead, so
/// these streams never end in an error.
///
/// Replaces `fetchSiteInfo`, `fetchObject`, `fetchHomeBanners` and
/// `postHomeBannerStat` in `services/api_service.dart`.
class ContentRepository {
  ContentRepository({
    required ApiClient apiClient,
    required ResponseCache cache,
  })  : _api = apiClient,
        _cache = cache;

  final ApiClient _api;
  final ResponseCache _cache;

  static const contentMaxAge = Duration(days: 1);

  /// `appSiteInfo`: setting name -> value (contact details, address, social
  /// links, opening hours).
  Stream<Result<JsonMap>> watchSiteInfo() => _cache.cacheFirst(
        key: 'appSiteInfo',
        maxAge: contentMaxAge,
        fetch: () => _api.post({'appSiteInfo': 'true'}),
        parse: (json) => _keyedObject(json, 'appSiteInfo'),
        fallback: () => ContentFallbacks.siteInfo,
      );

  /// `appHomeHighlights`: content key (glance, getaround, traveltips) ->
  /// image URL.
  Stream<Result<Map<String, String>>> watchHomeHighlights() =>
      _watchImages('appHomeHighlights', ContentFallbacks.homeHighlights);

  /// `appHomeRecommendations`: content key (explorekl, shop, stay, spa,
  /// medical, beyondkl) -> image URL.
  Stream<Result<Map<String, String>>> watchHomeRecommendations() =>
      _watchImages(
          'appHomeRecommendations', ContentFallbacks.homeRecommendations);

  /// `appHighlightsTransport`: content key (lrt, mrt, ktm, monorail, bus)
  /// -> image URL.
  Stream<Result<Map<String, String>>> watchTransport() =>
      _watchImages('appHighlightsTransport', ContentFallbacks.transport);

  /// `appHighlightsTravelTips`: content key (weather, timezone, currency,
  /// visa) -> image and link.
  Stream<Result<Map<String, TravelTip>>> watchTravelTips() =>
      _cache.cacheFirst(
        key: 'appHighlightsTravelTips',
        maxAge: contentMaxAge,
        fetch: () => _api.post({'appHighlightsTravelTips': 'true'}),
        parse: parseTravelTips,
        fallback: () => ContentFallbacks.travelTips,
      );

  /// Home carousel slides, without the ones that have no image. Not cached:
  /// when the request fails the carousel is hidden rather than showing stale
  /// banners.
  Future<Result<List<HomeBanner>>> getHomeBanners() async {
    final result = await _api.post({'appHomeBanners': '1'});
    return result.map(parseHomeBanners);
  }

  /// Parses an `appHomeBanners` response, dropping slides without an
  /// image. Shared with `HomeRepository`.
  static List<HomeBanner> parseHomeBanners(Object? decoded) =>
      jsonObjectList(decoded)
          .map(HomeBanner.fromJson)
          .where((b) => b.image.isNotEmpty)
          .toList();

  /// Records a banner impression ([clicked] false) or tap ([clicked] true).
  /// Callers can ignore the result: a lost statistic is not an error the
  /// user needs to see.
  Future<Result<void>> recordBannerStat(
    HomeBanner banner, {
    required bool clicked,
  }) async {
    final result = await _api.postRaw({
      'banner': '1',
      'banner_name': banner.name,
      'banner_filename': banner.filename,
      'clicks': clicked ? '1' : '0',
    });
    return result.map((_) {});
  }

  Stream<Result<Map<String, String>>> _watchImages(
    String action,
    Map<String, String> fallback,
  ) =>
      _cache.cacheFirst(
        key: action,
        maxAge: contentMaxAge,
        fetch: () => _api.post({action: 'true'}),
        parse: (json) => parseImageMap(json, action),
        fallback: () => fallback,
      );

  /// Parses `{contentkey: image}`, dropping empty images.
  static Map<String, String> parseImageMap(Object? json, String action) {
    final images = {
      for (final e in _keyedObject(json, action).entries)
        if (e.value != null && e.value.toString().isNotEmpty)
          e.key: e.value.toString(),
    };
    if (images.isEmpty) throw FormatException('$action returned no images');
    return images;
  }

  /// Parses `{contentkey: {image, link}}`.
  static Map<String, TravelTip> parseTravelTips(Object? json) {
    const action = 'appHighlightsTravelTips';
    final tips = {
      for (final e in _keyedObject(json, action).entries)
        if (e.value is Map)
          e.key: TravelTip.fromJson((e.value as Map).cast<String, dynamic>()),
    };
    if (tips.isEmpty) throw const FormatException('$action returned no tips');
    return tips;
  }

  /// A keyed-content response: an object, or (as some handlers answer) a
  /// list holding one. An empty object counts as a failure, so saved or
  /// built-in content is shown instead of nothing.
  static JsonMap _keyedObject(Object? json, String action) {
    final object = json is List && json.isNotEmpty ? json.first : json;
    final map = jsonObject(object, action);
    if (map.isEmpty) throw FormatException('$action returned no content');
    return map;
  }
}
