import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ============================================================
//  СОСТОЯНИЯ КУБИТА
// ============================================================

/// Базовый абстрактный класс для всех состояний калькулятора.
abstract class CalculatorState {}

/// Начальное состояние — форма ввода данных (пустая или с сохранёнными полями).
class CalculatorInputState extends CalculatorState {
  /// Последние введённые значения сохраняются при возврате назад.
  final String capital;
  final String term;
  final String rate;
  final bool agreeToProcessing;

  CalculatorInputState({
    this.capital = '',
    this.term = '',
    this.rate = '',
    this.agreeToProcessing = false,
  });
}

/// Состояние результата — отображает итоги расчёта.
class CalculatorResultState extends CalculatorState {
  final double capital;
  final double term;
  final double rate;
  final double interest;
  final double total;

  CalculatorResultState({
    required this.capital,
    required this.term,
    required this.rate,
    required this.interest,
    required this.total,
  });
}

// ============================================================
//  КУБИТ
// ============================================================

/// Кубит калькулятора простых процентов.
/// Хранит всю бизнес-логику и расчёты, отделяя их от UI.
class CalculatorCubit extends Cubit<CalculatorState> {
  CalculatorCubit() : super(CalculatorInputState());

  /// Выполняет расчёт простых процентов и переключает состояние на [CalculatorResultState].
  /// Формула: I = P × r × t / 100
  void calculate({
    required double capital,
    required double term,
    required double rate,
  }) {
    final double interest = capital * (rate / 100) * term;
    final double total = capital + interest;

    emit(CalculatorResultState(
      capital: capital,
      term: term,
      rate: rate,
      interest: interest,
      total: total,
    ));
  }

  /// Возвращает в состояние ввода, сохраняя предыдущие значения полей.
  void goBack({
    String capital = '',
    String term = '',
    String rate = '',
    bool agreeToProcessing = false,
  }) {
    emit(CalculatorInputState(
      capital: capital,
      term: term,
      rate: rate,
      agreeToProcessing: agreeToProcessing,
    ));
  }
}

// ============================================================
//  ТОЧКА ВХОДА
// ============================================================

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CalculatorCubit(),
      child: MaterialApp(
        title: 'Калькулятор простых процентов',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const CalculatorPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// ============================================================
//  ЕДИНСТВЕННАЯ СТРАНИЦА — меняет UI через состояния кубита
// ============================================================

class CalculatorPage extends StatelessWidget {
  const CalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalculatorCubit, CalculatorState>(
      builder: (context, state) {
        if (state is CalculatorResultState) {
          return _ResultView(state: state);
        }
        // По умолчанию — форма ввода
        return _InputView(
          state: state is CalculatorInputState ? state : CalculatorInputState(),
        );
      },
    );
  }
}

// ============================================================
//  ВИД: Форма ввода данных
// ============================================================

class _InputView extends StatefulWidget {
  final CalculatorInputState state;

  const _InputView({required this.state});

  @override
  State<_InputView> createState() => _InputViewState();
}

class _InputViewState extends State<_InputView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController capitalController;
  late final TextEditingController termController;
  late final TextEditingController rateController;

  late bool agreeToProcessing;

  @override
  void initState() {
    super.initState();
    // Восстанавливаем значения из состояния (при возврате назад)
    capitalController = TextEditingController(text: widget.state.capital);
    termController = TextEditingController(text: widget.state.term);
    rateController = TextEditingController(text: widget.state.rate);
    agreeToProcessing = widget.state.agreeToProcessing;
  }

  @override
  void dispose() {
    capitalController.dispose();
    termController.dispose();
    rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalculatorCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Иванов И. И.'), // ← Укажите своё ФИО
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Поле 1: Исходный капитал ---
              TextFormField(
                controller: capitalController,
                decoration: const InputDecoration(
                  labelText: 'Исходный капитал (руб.)',
                  hintText: 'Например: 10000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите исходный капитал';
                  }
                  final num? parsed = num.tryParse(value);
                  if (parsed == null || parsed <= 0) {
                    return 'Введите положительное число';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Поле 2: Срок ---
              TextFormField(
                controller: termController,
                decoration: const InputDecoration(
                  labelText: 'Срок начисления процентов (лет)',
                  hintText: 'Например: 5',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите срок';
                  }
                  final num? parsed = num.tryParse(value);
                  if (parsed == null || parsed <= 0) {
                    return 'Введите положительное число';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Поле 3: Ставка ---
              TextFormField(
                controller: rateController,
                decoration: const InputDecoration(
                  labelText: 'Ставка процентов (%)',
                  hintText: 'Например: 12',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.percent),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введите ставку процентов';
                  }
                  final num? parsed = num.tryParse(value);
                  if (parsed == null || parsed <= 0) {
                    return 'Введите положительное число';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Чекбокс согласия ---
              CheckboxListTile(
                title: const Text(
                  'Я согласен на обработку персональных данных',
                  style: TextStyle(fontSize: 16),
                ),
                value: agreeToProcessing,
                onChanged: (bool? value) {
                  setState(() {
                    agreeToProcessing = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: Colors.blueAccent,
              ),
              const SizedBox(height: 30),

              // --- Кнопка расчёта ---
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (agreeToProcessing) {
                        // Передаём данные в кубит — он выполнит расчёт
                        // и сменит состояние на CalculatorResultState
                        cubit.calculate(
                          capital: double.parse(capitalController.text),
                          term: double.parse(termController.text),
                          rate: double.parse(rateController.text),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Необходимо согласиться на обработку данных!',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Рассчитать проценты',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
//  ВИД: Результаты расчёта
// ============================================================

class _ResultView extends StatelessWidget {
  final CalculatorResultState state;

  const _ResultView({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalculatorCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Результаты расчёта'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        // Стрелка «назад» вызывает смену состояния через кубит,
        // а не Navigator.pop — экран один, навигация не используется
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => cubit.goBack(
            capital: state.capital.toString(),
            term: state.term.toString(),
            rate: state.rate.toString(),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildResultRow(
              'Исходный капитал',
              '${state.capital.toStringAsFixed(2)} руб.',
            ),
            const Divider(height: 32),
            _buildResultRow(
              'Срок',
              '${state.term.toStringAsFixed(2)} лет',
            ),
            const Divider(height: 32),
            _buildResultRow(
              'Ставка',
              '${state.rate.toStringAsFixed(2)} %',
            ),
            const Divider(height: 32),
            _buildResultRow(
              'Начисленные проценты',
              '${state.interest.toStringAsFixed(2)} руб.',
              isBold: true,
              color: Colors.green,
            ),
            const Divider(height: 32),
            _buildResultRow(
              'Итоговая сумма',
              '${state.total.toStringAsFixed(2)} руб.',
              isBold: true,
              color: Colors.blueAccent,
              fontSize: 22,
            ),

            const Spacer(),

            // Кнопка возврата меняет состояние кубита (не Navigator.pop)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () => cubit.goBack(
                  capital: state.capital.toString(),
                  term: state.term.toString(),
                  rate: state.rate.toString(),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.blueAccent, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Вернуться к вводу данных',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(
      String label,
      String value, {
        bool isBold = false,
        Color? color,
        double? fontSize,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 18, color: Colors.grey[700]),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize ?? 18,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: color ?? Colors.black87,
          ),
        ),
      ],
    );
  }
}
