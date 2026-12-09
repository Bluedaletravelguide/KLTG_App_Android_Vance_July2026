import 'package:flutter/material.dart';

/// Current conditions in Kuala Lumpur.
class WeatherInfo {
  final double temperatureC;
  final String description;
  final IconData icon;

  const WeatherInfo({
    required this.temperatureC,
    required this.description,
    required this.icon,
  });
}

/// One day of the Kuala Lumpur forecast.
class DailyForecast {
  final DateTime date;
  final double maxC;
  final double minC;
  final String description;
  final IconData icon;

  const DailyForecast({
    required this.date,
    required this.maxC,
    required this.minC,
    required this.description,
    required this.icon,
  });
}

/// Parses Open-Meteo's `current_weather=true` response.
/// Throws if the response does not have the expected shape.
WeatherInfo parseCurrentWeather(Map<String, dynamic> decoded) {
  final current = decoded['current_weather'];
  if (current is! Map) {
    throw Exception('Unexpected weather response shape');
  }
  final temp = (current['temperature'] as num).toDouble();
  final code = (current['weathercode'] as num).toInt();
  final described = _describeWeatherCode(code);
  return WeatherInfo(
    temperatureC: temp,
    description: described.$1,
    icon: described.$2,
  );
}

/// Parses Open-Meteo's `daily=...` forecast response.
/// Throws if the response does not have the expected shape.
List<DailyForecast> parseDailyForecast(Map<String, dynamic> decoded) {
  final daily = decoded['daily'];
  if (daily is! Map) throw Exception('Unexpected forecast response shape');
  final dates = (daily['time'] as List).cast<String>();
  final codes = (daily['weathercode'] as List).cast<num>();
  final maxes = (daily['temperature_2m_max'] as List).cast<num>();
  final mins = (daily['temperature_2m_min'] as List).cast<num>();
  return [
    for (var i = 0; i < dates.length; i++)
      () {
        final described = _describeWeatherCode(codes[i].toInt());
        return DailyForecast(
          date: DateTime.parse(dates[i]),
          maxC: maxes[i].toDouble(),
          minC: mins[i].toDouble(),
          description: described.$1,
          icon: described.$2,
        );
      }(),
  ];
}

// Maps WMO weather codes (used by Open-Meteo) to a short label + icon.
// https://open-meteo.com/en/docs#weathervariables
(String, IconData) _describeWeatherCode(int code) {
  if (code == 0) return ('Clear Sky', Icons.wb_sunny_rounded);
  if (code == 1) return ('Mostly Clear', Icons.wb_sunny_outlined);
  if (code == 2) return ('Partly Cloudy', Icons.wb_cloudy_outlined);
  if (code == 3) return ('Overcast', Icons.cloud_rounded);
  if (code == 45 || code == 48) return ('Foggy', Icons.foggy);
  if (code >= 51 && code <= 57) return ('Drizzle', Icons.water_drop_outlined);
  if (code >= 61 && code <= 67) return ('Rainy', Icons.water_drop_rounded);
  if (code >= 71 && code <= 77) return ('Snowy', Icons.ac_unit_rounded);
  if (code >= 80 && code <= 82) return ('Showers', Icons.umbrella_rounded);
  if (code >= 95) return ('Thunderstorm', Icons.thunderstorm_rounded);
  return ('Partly Cloudy', Icons.wb_cloudy_outlined);
}
