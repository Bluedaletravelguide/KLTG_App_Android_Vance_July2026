import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/models/home_banner.dart';

/// Company and home-screen content: site info (contact details, socials)
/// and the home banner carousel with its impression/tap statistics.
///
/// Replaces `fetchSiteInfo`, `fetchHomeBanners` and `postHomeBannerStat` in
/// `services/api_service.dart`.
class ContentRepository {
  ContentRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  /// Contact details, address and social links.
  ///
  /// The backend's appSiteInfo table was never migrated to the live server,
  /// so this is hardcoded from kltheguide.com.my's own About Us / Contact
  /// pages. Working hours other than weekdays were never published.
  Future<Result<JsonMap>> getSiteInfo() async => const Result.ok(_siteInfo);

  /// Home carousel slides, without the ones that have no image. Not cached:
  /// when the request fails the carousel is hidden rather than showing stale
  /// banners.
  Future<Result<List<HomeBanner>>> getHomeBanners() async {
    final result = await _api.post({'appHomeBanners': '1'});
    return result.map((decoded) => jsonObjectList(decoded)
        .map(HomeBanner.fromJson)
        .where((b) => b.image.isNotEmpty)
        .toList());
  }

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

  static const JsonMap _siteInfo = {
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
  };
}
