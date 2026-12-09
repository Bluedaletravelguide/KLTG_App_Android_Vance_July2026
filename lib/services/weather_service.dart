import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kltheguide/data/models/weather.dart';

// The models and parsing moved to data/models/weather.dart (shared with
// WeatherRepository); re-exported so existing imports keep working.
export 'package:kltheguide/data/models/weather.dart'
    show WeatherInfo, DailyForecast;

// Kuala Lumpur city centre — this app is KL-specific, so the location is
// fixed rather than using geolocation (avoids a permission prompt for a
// value that's already implied by the app's purpose).
const double _klLatitude = 3.1390;
const double _klLongitude = 101.6869;

class WeatherService {
  static Future<WeatherInfo> fetchKLWeather() async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$_klLatitude&longitude=$_klLongitude'
      '&current_weather=true',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Weather request failed: ${res.statusCode}');
    }
    return parseCurrentWeather(jsonDecode(res.body) as Map<String, dynamic>);
  }

  static Future<List<DailyForecast>> fetchKLForecast() async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$_klLatitude&longitude=$_klLongitude'
      '&daily=weathercode,temperature_2m_max,temperature_2m_min'
      '&timezone=Asia%2FKuala_Lumpur'
      '&forecast_days=6',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Forecast request failed: ${res.statusCode}');
    }
    return parseForecast(jsonDecode(res.body) as Map<String, dynamic>);
  }

  static List<DailyForecast> parseForecast(Map<String, dynamic> decoded) =>
      parseDailyForecast(decoded);
}
