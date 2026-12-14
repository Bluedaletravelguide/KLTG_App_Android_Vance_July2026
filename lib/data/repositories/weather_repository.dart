import 'package:kltheguide/core/json.dart';
import 'package:kltheguide/core/result.dart';
import 'package:kltheguide/data/models/weather.dart';
import 'package:kltheguide/data/services/api_client.dart';

/// Kuala Lumpur weather from Open-Meteo (free, no key).
///
/// Replaces `WeatherService` in `services/weather_service.dart`.
class WeatherRepository {
  WeatherRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  // Kuala Lumpur city centre. The app is KL-specific, so the location is
  // fixed instead of asking for location permission.
  static const _latitude = 3.1390;
  static const _longitude = 101.6869;
  static const timeout = Duration(seconds: 10);

  /// Open-Meteo request for the current weather; parse the response with
  /// `parseCurrentWeather`. Shared with `HomeRepository`.
  static final Uri currentWeatherUri =
      _forecastUri({'current_weather': 'true'});

  /// Open-Meteo request for today plus the next five days; parse the
  /// response with `parseDailyForecast`. Shared with `HomeRepository`.
  static final Uri dailyForecastUri = _forecastUri({
    'daily': 'weathercode,temperature_2m_max,temperature_2m_min',
    'timezone': 'Asia/Kuala_Lumpur',
    'forecast_days': '6',
  });

  Future<Result<WeatherInfo>> getCurrentWeather() async {
    final result = await _api.getJson(currentWeatherUri, timeout: timeout);
    return result.map(
        (decoded) => parseCurrentWeather(jsonObject(decoded, 'Open-Meteo')));
  }

  /// Today plus the next five days.
  Future<Result<List<DailyForecast>>> getForecast() async {
    final result = await _api.getJson(dailyForecastUri, timeout: timeout);
    return result.map(
        (decoded) => parseDailyForecast(jsonObject(decoded, 'Open-Meteo')));
  }

  static Uri _forecastUri(Map<String, String> params) =>
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '$_latitude',
        'longitude': '$_longitude',
        ...params,
      });
}
