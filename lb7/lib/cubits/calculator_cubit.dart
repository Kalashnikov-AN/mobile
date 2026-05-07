// lib/cubits/calculator_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/weather_model.dart';
import '../services/storage_service.dart';
import 'calculator_state.dart';

class CalculatorCubit extends Cubit<CalculatorState> {
  final StorageService _storageService;

  CalculatorCubit({required StorageService storageService})
      : _storageService = storageService,
        super(CalculatorInitial([]));

  Future<void> loadHistory() async {
    final history = await _storageService.loadConversionHistory();
    emit(CalculatorInitial(history));
  }

  /// Конвертация м/с → км/ч
  Future<void> convertMsToKmh(double ms) async {
    if (ms < 0) {
      emit(CalculatorError('Скорость не может быть отрицательной'));
      return;
    }
    final kmh = ms * 3.6;
    final record = ConversionRecord(
      inputValue: ms,
      inputUnit: 'м/с',
      result: double.parse(kmh.toStringAsFixed(2)),
      resultUnit: 'км/ч',
      createdAt: DateTime.now(),
    );
    await _storageService.saveConversionRecord(record);
    final history = await _storageService.loadConversionHistory();
    emit(CalculatorResult(
      inputValue: ms,
      inputUnit: 'м/с',
      result: double.parse(kmh.toStringAsFixed(2)),
      resultUnit: 'км/ч',
      history: history,
    ));
  }

  /// Конвертация км/ч → м/с
  Future<void> convertKmhToMs(double kmh) async {
    if (kmh < 0) {
      emit(CalculatorError('Скорость не может быть отрицательной'));
      return;
    }
    final ms = kmh / 3.6;
    final record = ConversionRecord(
      inputValue: kmh,
      inputUnit: 'км/ч',
      result: double.parse(ms.toStringAsFixed(2)),
      resultUnit: 'м/с',
      createdAt: DateTime.now(),
    );
    await _storageService.saveConversionRecord(record);
    final history = await _storageService.loadConversionHistory();
    emit(CalculatorResult(
      inputValue: kmh,
      inputUnit: 'км/ч',
      result: double.parse(ms.toStringAsFixed(2)),
      resultUnit: 'м/с',
      history: history,
    ));
  }

  Future<void> clearHistory() async {
    await _storageService.clearConversionHistory();
    emit(CalculatorInitial([]));
  }

  /// Описание силы ветра по шкале Бофорта (по м/с)
  static String beaufortDescription(double ms) {
    if (ms < 0.3) return '0 — Штиль';
    if (ms < 1.6) return '1 — Тихий';
    if (ms < 3.4) return '2 — Лёгкий';
    if (ms < 5.5) return '3 — Слабый';
    if (ms < 8.0) return '4 — Умеренный';
    if (ms < 10.8) return '5 — Свежий';
    if (ms < 13.9) return '6 — Сильный';
    if (ms < 17.2) return '7 — Крепкий';
    if (ms < 20.8) return '8 — Очень крепкий';
    if (ms < 24.5) return '9 — Шторм';
    if (ms < 28.5) return '10 — Сильный шторм';
    if (ms < 32.7) return '11 — Жестокий шторм';
    return '12 — Ураган';
  }
}
