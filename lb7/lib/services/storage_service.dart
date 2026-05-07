// lib/services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';

class StorageService {
  static const String _weatherHistoryKey = 'weather_history';
  static const String _conversionHistoryKey = 'conversion_history';
  static const int _maxRecords = 20;

  // ─── История запросов погоды ─────────────────────────────────────────────

  Future<List<WeatherModel>> loadWeatherHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_weatherHistoryKey) ?? [];
    return raw
        .map((s) => WeatherModel.fromJson(json.decode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveWeatherRecord(WeatherModel weather) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await loadWeatherHistory();

    // Вставляем новую запись в начало и обрезаем до лимита
    history.insert(0, weather);
    final trimmed = history.take(_maxRecords).toList();

    await prefs.setStringList(
      _weatherHistoryKey,
      trimmed.map((w) => json.encode(w.toJson())).toList(),
    );
  }

  Future<void> clearWeatherHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_weatherHistoryKey);
  }

  // ─── История конвертера ──────────────────────────────────────────────────

  Future<List<ConversionRecord>> loadConversionHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_conversionHistoryKey) ?? [];
    return raw
        .map((s) =>
            ConversionRecord.fromJson(json.decode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveConversionRecord(ConversionRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await loadConversionHistory();

    history.insert(0, record);
    final trimmed = history.take(_maxRecords).toList();

    await prefs.setStringList(
      _conversionHistoryKey,
      trimmed.map((r) => json.encode(r.toJson())).toList(),
    );
  }

  Future<void> clearConversionHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_conversionHistoryKey);
  }
}
