// lib/cubits/calculator_state.dart

import '../models/weather_model.dart';

abstract class CalculatorState {}

class CalculatorInitial extends CalculatorState {
  final List<ConversionRecord> history;
  CalculatorInitial(this.history);
}

class CalculatorResult extends CalculatorState {
  final double inputValue;
  final String inputUnit;
  final double result;
  final String resultUnit;
  final List<ConversionRecord> history;

  CalculatorResult({
    required this.inputValue,
    required this.inputUnit,
    required this.result,
    required this.resultUnit,
    required this.history,
  });
}

class CalculatorError extends CalculatorState {
  final String message;
  CalculatorError(this.message);
}
