import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/data/models/travel_tip.dart';

/// Built-in content used only when the server cannot be reached and nothing
/// was saved yet (see `ContentRepository`). These are the values the app
/// hardcoded before the backend tables were confirmed live; keep them
/// roughly in step with the server so a first offline launch still looks
/// right.
///
/// Copies of these also remain in `home_page_v2.dart` and `highlights.dart`
/// until those pages move to the repositories (T06+).
abstract final class ContentFallbacks {
  /// `appSiteInfo`: setting name -> value.
  static const JsonMap siteInfo = {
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

  /// `appHomeHighlights`: content key -> image URL.
  static const Map<String, String> homeHighlights = {
    'glance':
        'https://new.kltheguide.com.my/assets/img/highlights/kl@aglance.jpg',
    'getaround':
        'https://new.kltheguide.com.my/assets/img/highlights/gettingaroundkl.jpg',
    'traveltips':
        'https://new.kltheguide.com.my/assets/img/highlights/traveltips.jpg',
  };

  /// `appHomeRecommendations`: content key -> image URL.
  static const Map<String, String> homeRecommendations = {
    'explorekl':
        'https://new.kltheguide.com.my/assets/img/recommendation/ExploringKL.jpg',
    'shop':
        'https://new.kltheguide.com.my/assets/img/recommendation/ShopLikeLocal.jpg',
    'stay':
        'https://new.kltheguide.com.my/assets/img/recommendation/PlaceToStay.jpg',
    'spa':
        'https://new.kltheguide.com.my/assets/img/recommendation/SpaTime.jpg',
    'medical':
        'https://new.kltheguide.com.my/assets/img/recommendation/MedicalTourism.jpg',
    'beyondkl':
        'https://new.kltheguide.com.my/assets/img/recommendation/BeyondKL.jpg',
  };

  /// `appHighlightsTransport`: content key -> image URL.
  static const Map<String, String> transport = {
    'lrt': 'https://new.kltheguide.com.my/asset-backups/opt/LRT_Logo.jpg',
    'mrt': 'https://new.kltheguide.com.my/asset-backups/opt/MRT_Logo.jpg',
    'ktm': 'https://new.kltheguide.com.my/asset-backups/opt/KTM_Logo.jpg',
    'monorail':
        'https://new.kltheguide.com.my/asset-backups/opt/Monorai_Logo.jpg',
    'bus': 'https://new.kltheguide.com.my/asset-backups/opt/RapidKL_Logo.jpg',
  };

  static const String _travelTipsLink =
      'https://new.kltheguide.com.my/travel-tips.php';

  /// `appHighlightsTravelTips`: content key -> image and link. No images:
  /// the page shows an icon banner instead.
  static const Map<String, TravelTip> travelTips = {
    'weather': TravelTip(image: '', link: _travelTipsLink),
    'timezone': TravelTip(image: '', link: _travelTipsLink),
    'currency': TravelTip(image: '', link: _travelTipsLink),
    'visa': TravelTip(image: '', link: _travelTipsLink),
  };
}
