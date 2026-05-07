// lib/cubits/weather_state.dart

import '../models/weather_model.dart';

abstract class WeatherState {}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final WeatherModel weather;
  final List<WeatherModel> history;

  WeatherLoaded({required this.weather, required this.history});
}

class WeatherHistoryLoaded extends WeatherState {
  final List<WeatherModel> history;

  WeatherHistoryLoaded(this.history);
}

class WeatherError extends WeatherState {
  final String message;

  WeatherError(this.message);
}
