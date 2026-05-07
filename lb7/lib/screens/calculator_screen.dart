// lib/screens/calculator_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubits/calculator_cubit.dart';
import '../cubits/calculator_state.dart';
import '../models/weather_model.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final TextEditingController _inputController = TextEditingController();
  final _fmt = DateFormat('dd.MM HH:mm');

  /// true = м/с → км/ч, false = км/ч → м/с
  bool _isMsToKmh = true;

  @override
  void initState() {
    super.initState();
    context.read<CalculatorCubit>().loadHistory();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    FocusScope.of(context).unfocus();
    final raw = _inputController.text.replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректное число')),
      );
      return;
    }
    if (_isMsToKmh) {
      context.read<CalculatorCubit>().convertMsToKmh(value);
    } else {
      context.read<CalculatorCubit>().convertKmhToMs(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('⚙️ Конвертер скорости ветра'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Очистить историю',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              context.read<CalculatorCubit>().clearHistory();
              _inputController.clear();
            },
          ),
        ],
      ),
      body: BlocBuilder<CalculatorCubit, CalculatorState>(
        builder: (context, state) {
          final List<ConversionRecord> history = switch (state) {
            CalculatorInitial s => s.history,
            CalculatorResult s => s.history,
            _ => [],
          };

          final double? resultValue = state is CalculatorResult ? state.result : null;
          final String? resultUnit = state is CalculatorResult ? state.resultUnit : null;
          final double? inputVal = state is CalculatorResult ? state.inputValue : null;
          final String? inputUnit = state is CalculatorResult ? state.inputUnit : null;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              // ── Справочник единиц ─────────────────────────────────────────
              _UnitInfoCard(),

              const SizedBox(height: 16),

              // ── Переключатель направления конвертации ─────────────────────
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ModeButton(
                            label: 'м/с  →  км/ч',
                            selected: _isMsToKmh,
                            onTap: () => setState(() => _isMsToKmh = true),
                          ),
                          const SizedBox(width: 8),
                          _ModeButton(
                            label: 'км/ч  →  м/с',
                            selected: !_isMsToKmh,
                            onTap: () => setState(() => _isMsToKmh = false),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Ввод
                      TextField(
                        controller: _inputController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _convert(),
                        decoration: InputDecoration(
                          labelText: _isMsToKmh
                              ? 'Скорость, м/с'
                              : 'Скорость, км/ч',
                          suffixText:
                              _isMsToKmh ? 'м/с' : 'км/ч',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _convert,
                          icon: const Icon(Icons.calculate_outlined),
                          label: const Text('Конвертировать'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Результат ─────────────────────────────────────────────────
              if (resultValue != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: cs.primaryContainer,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text('Результат',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Text(
                          '${inputVal!.toStringAsFixed(2)} $inputUnit',
                          style: const TextStyle(fontSize: 18),
                        ),
                        const Icon(Icons.arrow_downward),
                        Text(
                          '${resultValue.toStringAsFixed(2)} $resultUnit',
                          style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        // Шкала Бофорта
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: cs.surface.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Шкала Бофорта: ${CalculatorCubit.beaufortDescription(inputUnit == 'м/с' ? inputVal : resultValue)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              if (state is CalculatorError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(state.message,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center),
                ),

              // ── История конвертаций ───────────────────────────────────────
              if (history.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text('История конвертаций',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...history.map((r) => _ConversionTile(r: r, fmt: _fmt)),
                const SizedBox(height: 24),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeButton(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? cs.primary : cs.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? cs.onPrimary : cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _UnitInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📐 Формулы конвертации',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            _formulaRow('м/с → км/ч', 'V(км/ч) = V(м/с) × 3.6'),
            _formulaRow('км/ч → м/с', 'V(м/с) = V(км/ч) ÷ 3.6'),
          ],
        ),
      ),
    );
  }

  Widget _formulaRow(String label, String formula) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Text('$label:  ',
                style: const TextStyle(color: Colors.blueGrey)),
            Text(formula, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _ConversionTile extends StatelessWidget {
  final ConversionRecord r;
  final DateFormat fmt;
  const _ConversionTile({required this.r, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading:
            const CircleAvatar(child: Icon(Icons.wind_power, size: 18)),
        title: Text(r.label,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
            'Бофорт: ${CalculatorCubit.beaufortDescription(r.inputUnit == 'м/с' ? r.inputValue : r.result)}'),
        trailing: Text(fmt.format(r.createdAt),
            style: const TextStyle(fontSize: 11)),
      ),
    );
  }
}
