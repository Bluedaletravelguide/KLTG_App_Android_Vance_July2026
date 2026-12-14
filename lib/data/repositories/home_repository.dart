import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/weather.dart';
import 'package:kltheguide/data/repositories/content_repository.dart';
import 'package:kltheguide/data/repositories/weather_repository.dart';
import 'package:kltheguide/data/services/api_client.dart';
import 'package:kltheguide/data/services/response_cache.dart';
import 'package:kltheguide/models/home_banner.dart';

/// Everything the Home screen loads, cache-first: each `watch*` stream
/// emits saved content at once (if any, and not older than the source's
/// max age), then the fresh network value. If the network fails while
/// saved content is shown, the stream just ends; with nothing saved it
/// emits the error. See [ResponseCache.cacheFirst].
///
/// Home's data:
/// * banners (`appHomeBanners`, in `HomeBannerCarousel`)
/// * current weather and the 6-day forecast (Open-Meteo, the forecast in
///   the weather sheet)
/// * site info, highlight and recommendation card images (`appSiteInfo`,
///   `appHomeHighlights`, `appHomeRecommendations`), from
///   [ContentRepository]: these fall back to built-in content
///   (`ContentFallbacks`) instead of ending in an error. `home_page_v2.dart`
///   still uses its own hardcoded copies until it is migrated.
///
/// Banner impression/tap statistics are writes: keep using
/// `ContentRepository.recordBannerStat`.
///
/// Usage in a Home view model (T06+), one subscription per section:
///
/// ```dart
/// class HomeViewModel extends ChangeNotifier {
///   HomeViewModel(this._home);
///   final HomeRepository _home;
///   StreamSubscription<Result<List<HomeBanner>>>? _bannersSub;
///   List<HomeBanner> banners = const [];
///   bool bannersFailed = false;
///
///   void load() {
///     _bannersSub?.cancel(); // also cancel on pull-to-refresh / dispose
///     _bannersSub = _home.watchBanners().listen((result) {
///       switch (result) {
///         case Ok(:final value):
///           banners = value; // cached first, then fresh
///           bannersFailed = false;
///         case Error():
///           bannersFailed = banners.isEmpty; // only when nothing to show
///       }
///       notifyListeners();
///     });
///   }
/// }
/// ```
class HomeRepository {
  HomeRepository({
    required ApiClient apiClient,
    required ResponseCache cache,
    required ContentRepository content,
  })  : _api = apiClient,
        _cache = cache,
        _content = content;

  final ApiClient _api;
  final ResponseCache _cache;
  final ContentRepository _content;

  /// Banners change rarely; a week-old carousel beats an empty one.
  static const bannersMaxAge = Duration(days: 7);

  /// Older "current" weather would be misleading.
  static const currentWeatherMaxAge = Duration(hours: 3);

  /// Covers today; older forecasts start with days already past.
  static const forecastMaxAge = Duration(hours: 12);

  Stream<Result<List<HomeBanner>>> watchBanners() => _cache.cacheFirst(
        key: 'home_banners',
        maxAge: bannersMaxAge,
        fetch: () => _api.post({'appHomeBanners': '1'}),
        parse: ContentRepository.parseHomeBanners,
      );

  Stream<Result<WeatherInfo>> watchCurrentWeather() => _cache.cacheFirst(
        key: 'home_weather_current',
        maxAge: currentWeatherMaxAge,
        fetch: () => _api.getJson(WeatherRepository.currentWeatherUri,
            timeout: WeatherRepository.timeout),
        parse: (json) => parseCurrentWeather(jsonObject(json, 'Open-Meteo')),
      );

  Stream<Result<List<DailyForecast>>> watchForecast() => _cache.cacheFirst(
        key: 'home_weather_forecast',
        maxAge: forecastMaxAge,
        fetch: () => _api.getJson(WeatherRepository.dailyForecastUri,
            timeout: WeatherRepository.timeout),
        parse: (json) => parseDailyForecast(jsonObject(json, 'Open-Meteo')),
      );

  /// Contact details and social links. See
  /// [ContentRepository.watchSiteInfo].
  Stream<Result<JsonMap>> watchSiteInfo() => _content.watchSiteInfo();

  /// Highlight card images by content key. See
  /// [ContentRepository.watchHomeHighlights].
  Stream<Result<Map<String, String>>> watchHighlights() =>
      _content.watchHomeHighlights();

  /// Recommendation card images by content key. See
  /// [ContentRepository.watchHomeRecommendations].
  Stream<Result<Map<String, String>>> watchRecommendations() =>
      _content.watchHomeRecommendations();
}
