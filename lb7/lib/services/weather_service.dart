// lib/services/weather_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // Шаг 1 — Geocoding API (тоже Open-Meteo, без ключа)
  static const String _geoUrl =
      'https://geocoding-api.open-meteo.com/v1/search';

  // Шаг 2 — Forecast API
  static const String _weatherUrl = 'https://api.open-meteo.com/v1/forecast';

  /// Найти координаты города через Open-Meteo Geocoding
  Future<Map<String, dynamic>> _getCoordinates(String city) async {
    final uri = Uri.parse(
      '$_geoUrl?name=${Uri.encodeComponent(city)}&count=1&language=ru&format=json',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Ошибка геокодинга: ${response.statusCode}');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) {
      throw Exception('Город "$city" не найден');
    }

    final place = results[0] as Map<String, dynamic>;
    return {
      'lat': place['latitude'] as double,
      'lon': place['longitude'] as double,
      'name': place['name'] as String,
      'country': place['country'] as String? ?? '',
      'admin1': place['admin1'] as String? ?? '',
    };
  }

  /// Получить текущую погоду по координатам
  Future<WeatherModel> fetchWeather(String city) async {
    final geo = await _getCoordinates(city);

    // wind_speed_unit=ms — скорость ветра будет в м/с
    final uri = Uri.parse(
      '$_weatherUrl'
          '?latitude=${geo['lat']}'
          '&longitude=${geo['lon']}'
          '&current=temperature_2m,relative_humidity_2m,'
          'weather_code,wind_speed_10m,wind_direction_10m,uv_index'
          '&wind_speed_unit=ms'
          '&temperature_unit=celsius'
          '&timezone=auto'
          '&forecast_days=1',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Ошибка получения погоды: ${response.statusCode}');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>;

    final double ms = (current['wind_speed_10m'] as num).toDouble();
    final double kmh = double.parse((ms * 3.6).toStringAsFixed(2));
    final double tempC = (current['temperature_2m'] as num).toDouble();

    final cityName = (geo['admin1'] as String).isNotEmpty
        ? '${geo['name']}, ${geo['admin1']}'
        : '${geo['name']}, ${geo['country']}';

    return WeatherModel(
      city: cityName,
      temperatureC: tempC,
      temperatureF: double.parse(((tempC * 9 / 5) + 32).toStringAsFixed(1)),
      weatherText: _wmoDescription(current['weather_code'] as int),
      weatherIcon: _wmoIcon(current['weather_code'] as int),
      windSpeedMs: double.parse(ms.toStringAsFixed(2)),
      windSpeedKmh: kmh,
      windDirection:
      _degToDirection((current['wind_direction_10m'] as num).toDouble()),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      uvIndex: (current['uv_index'] as num? ?? 0).toDouble(),
      fetchedAt: DateTime.now(),
    );
  }

  // ── WMO Weather Codes → русское описание ─────────────────────────────────
  static String _wmoDescription(int code) {
    const map = {
      0: 'Ясно',
      1: 'Преимущественно ясно',
      2: 'Переменная облачность',
      3: 'Пасмурно',
      45: 'Туман',
      48: 'Осадки в виде изморози',
      51: 'Лёгкая морось',
      53: 'Умеренная морось',
      55: 'Сильная морось',
      61: 'Небольшой дождь',
      63: 'Умеренный дождь',
      65: 'Сильный дождь',
      71: 'Небольшой снег',
      73: 'Умеренный снег',
      75: 'Сильный снег',
      77: 'Снежная крупа',
      80: 'Ливень (слабый)',
      81: 'Ливень (умеренный)',
      82: 'Ливень (сильный)',
      85: 'Ливневый снег',
      95: 'Гроза',
      96: 'Гроза с градом',
      99: 'Сильная гроза с градом',
    };
    return map[code] ?? 'Переменная облачность';
  }

  static String _wmoIcon(int code) {
    if (code == 0) return '☀️';
    if (code <= 2) return '🌤️';
    if (code == 3) return '☁️';
    if (code <= 48) return '🌫️';
    if (code <= 55) return '🌦️';
    if (code <= 65) return '🌧️';
    if (code <= 77) return '❄️';
    if (code <= 82) return '⛈️';
    if (code <= 85) return '🌨️';
    return '⛈️';
  }

  /// Градусы → сторона света (8 направлений)
  static String _degToDirection(double deg) {
    const dirs = ['С', 'СВ', 'В', 'ЮВ', 'Ю', 'ЮЗ', 'З', 'СЗ'];
    return dirs[((deg + 22.5) / 45).floor() % 8];
  }
}
