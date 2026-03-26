import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор простых процентов',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const FirstScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class FirstScreen extends StatefulWidget {
  const FirstScreen({super.key});

  @override
  State<FirstScreen> createState() => _FirstScreenState();
}

class _FirstScreenState extends State<FirstScreen> {
  final _formKey = GlobalKey<FormState>();

  // Контроллеры для получения значений из полей
  final capitalController = TextEditingController();
  final termController = TextEditingController();
  final rateController = TextEditingController();

  // Переменная для чекбокса
  bool agreeToProcessing = false;

  @override
  void dispose() {
    capitalController.dispose();
    termController.dispose();
    rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar с указанием ФИО (замените на своё)
      appBar: AppBar(
        title: const Text('Ваше ФИО'), // ←←← Здесь укажите своё полное имя (Фамилия И. О.)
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
              // Поле 1: Исходный капитал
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

              // Поле 2: Срок начисления процентов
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

              // Поле 3: Ставка процентов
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

              // Чекбокс согласия на обработку данных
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

              // Кнопка расчёта
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    // Валидация формы
                    if (_formKey.currentState!.validate()) {
                      // Дополнительная проверка чекбокса
                      if (agreeToProcessing) {
                        // Получаем значения (теория: обращаемся к .text контроллера)
                        final double capital = double.parse(capitalController.text);
                        final double term = double.parse(termController.text);
                        final double rate = double.parse(rateController.text);

                        // Передаём данные на второй экран через Navigator.push
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SecondScreen(
                              capital: capital,
                              term: term,
                              rate: rate,
                            ),
                          ),
                        );
                      } else {
                        // Если чекбокс не отмечен — показываем ошибку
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

// Второй экран — результаты расчёта
class SecondScreen extends StatelessWidget {
  final double capital;
  final double term;
  final double rate;

  const SecondScreen({
    super.key,
    required this.capital,
    required this.term,
    required this.rate,
  });

  @override
  Widget build(BuildContext context) {
    // Расчёт простых процентов по формуле I = P × r × t / 100
    final double interest = capital * (rate / 100) * term;
    final double total = capital + interest;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Результаты расчёта'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildResultRow('Исходный капитал', '${capital.toStringAsFixed(2)} руб.'),
            const Divider(height: 32),
            _buildResultRow('Срок', '${term.toStringAsFixed(2)} лет'),
            const Divider(height: 32),
            _buildResultRow('Ставка', '${rate.toStringAsFixed(2)} %'),
            const Divider(height: 32),
            _buildResultRow('Начисленные проценты', '${interest.toStringAsFixed(2)} руб.',
                isBold: true, color: Colors.green),
            const Divider(height: 32),
            _buildResultRow('Итоговая сумма', '${total.toStringAsFixed(2)} руб.',
                isBold: true, color: Colors.blueAccent, fontSize: 22),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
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

  Widget _buildResultRow(String label, String value,
      {bool isBold = false, Color? color, double? fontSize}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey[700],
          ),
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