// lib/cubits/weather_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/storage_service.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final WeatherService _weatherService;
  final StorageService _storageService;

  WeatherCubit({
    required WeatherService weatherService,
    required StorageService storageService,
  })  : _weatherService = weatherService,
        _storageService = storageService,
        super(WeatherInitial());

  /// Загрузить погоду по городу
  Future<void> fetchWeather(String city) async {
    if (city.trim().isEmpty) return;

    emit(WeatherLoading());
    try {
      final weather = await _weatherService.fetchWeather(city.trim());
      await _storageService.saveWeatherRecord(weather);
      final history = await _storageService.loadWeatherHistory();
      emit(WeatherLoaded(weather: weather, history: history));
    } catch (e) {
      emit(WeatherError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// Загрузить только историю (при открытии приложения)
  Future<void> loadHistory() async {
    try {
      final history = await _storageService.loadWeatherHistory();
      emit(WeatherHistoryLoaded(history));
    } catch (_) {
      emit(WeatherHistoryLoaded([]));
    }
  }

  /// Очистить историю
  Future<void> clearHistory() async {
    await _storageService.clearWeatherHistory();
    emit(WeatherHistoryLoaded([]));
  }
}
