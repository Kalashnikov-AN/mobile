// lib/models/weather_model.dart

class WeatherModel {
  final String city;
  final double temperatureC;
  final double temperatureF;
  final String weatherText;
  final String weatherIcon;
  final double windSpeedMs;      // м/с
  final double windSpeedKmh;     // км/ч
  final String windDirection;
  final int humidity;
  final double uvIndex;
  final DateTime fetchedAt;

  WeatherModel({
    required this.city,
    required this.temperatureC,
    required this.temperatureF,
    required this.weatherText,
    required this.weatherIcon,
    required this.windSpeedMs,
    required this.windSpeedKmh,
    required this.windDirection,
    required this.humidity,
    required this.uvIndex,
    required this.fetchedAt,
  });

  // Данные заполняются напрямую в WeatherService (Open-Meteo)

  /// Сериализация для SharedPreferences (JSON-строка)
  Map<String, dynamic> toJson() => {
    'city': city,
    'temperatureC': temperatureC,
    'temperatureF': temperatureF,
    'weatherText': weatherText,
    'weatherIcon': weatherIcon,
    'windSpeedMs': windSpeedMs,
    'windSpeedKmh': windSpeedKmh,
    'windDirection': windDirection,
    'humidity': humidity,
    'uvIndex': uvIndex,
    'fetchedAt': fetchedAt.toIso8601String(),
  };

  factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(
    city: json['city'] as String,
    temperatureC: (json['temperatureC'] as num).toDouble(),
    temperatureF: (json['temperatureF'] as num).toDouble(),
    weatherText: json['weatherText'] as String,
    weatherIcon: json['weatherIcon'] as String,
    windSpeedMs: (json['windSpeedMs'] as num).toDouble(),
    windSpeedKmh: (json['windSpeedKmh'] as num).toDouble(),
    windDirection: json['windDirection'] as String,
    humidity: (json['humidity'] as num).toInt(),
    uvIndex: (json['uvIndex'] as num).toDouble(),
    fetchedAt: DateTime.parse(json['fetchedAt'] as String),
  );
}

// ─── Модель записи истории конвертера ────────────────────────────────────────

class ConversionRecord {
  final double inputValue;
  final String inputUnit;  // 'ms' или 'kmh'
  final double result;
  final String resultUnit;
  final DateTime createdAt;

  ConversionRecord({
    required this.inputValue,
    required this.inputUnit,
    required this.result,
    required this.resultUnit,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'inputValue': inputValue,
    'inputUnit': inputUnit,
    'result': result,
    'resultUnit': resultUnit,
    'createdAt': createdAt.toIso8601String(),
  };

  factory ConversionRecord.fromJson(Map<String, dynamic> json) =>
      ConversionRecord(
        inputValue: (json['inputValue'] as num).toDouble(),
        result: (json['result'] as num).toDouble(),
        inputUnit: json['inputUnit'] as String,
        resultUnit: json['resultUnit'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  String get label =>
      '${inputValue.toStringAsFixed(2)} $inputUnit → ${result.toStringAsFixed(2)} $resultUnit';
}
