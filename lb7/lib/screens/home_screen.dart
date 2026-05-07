// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../cubits/weather_cubit.dart';
import '../cubits/weather_state.dart';
import '../models/weather_model.dart';
import 'developer_screen.dart';
import 'calculator_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();
  final _fmt = DateFormat('dd.MM.yyyy HH:mm');

  @override
  void initState() {
    super.initState();
    context.read<WeatherCubit>().loadHistory();
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    context.read<WeatherCubit>().fetchWeather(_cityController.text);
  }

  /// Открыть карту ветров (дополнительная функция)
  Future<void> _openWindMap() async {
    const url = 'https://www.windy.com';
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось открыть карту ветров')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text('🌬️ Погода и ветер'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Карта ветров',
            onPressed: _openWindMap,
            icon: const Icon(Icons.map_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'developer') {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const DeveloperScreen()));
              } else if (v == 'calculator') {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CalculatorScreen()));
              } else if (v == 'clear') {
                context.read<WeatherCubit>().clearHistory();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'calculator', child: Text('⚙️ Конвертер')),
              PopupMenuItem(value: 'developer', child: Text('👤 Разработчик')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'clear', child: Text('🗑️ Очистить историю')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Поле поиска ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                      hintText: 'Введите город...',
                      prefixIcon: const Icon(Icons.location_city),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _search,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 18),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Icon(Icons.search),
                ),
              ],
            ),
          ),

          // ── Нижняя панель быстрого доступа ───────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _QuickChip(
                  label: '⚙️ Конвертер',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CalculatorScreen())),
                ),
                const SizedBox(width: 8),
                _QuickChip(
                  label: '🗺️ Карта ветров',
                  onTap: _openWindMap,
                ),
                const SizedBox(width: 8),
                _QuickChip(
                  label: '👤 Разработчик',
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const DeveloperScreen())),
                ),
              ],
            ),
          ),

          const Divider(height: 16),

          // ── Основной контент ─────────────────────────────────────────────
          Expanded(
            child: BlocBuilder<WeatherCubit, WeatherState>(
              builder: (context, state) {
                if (state is WeatherLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is WeatherError) {
                  return _ErrorView(message: state.message);
                }

                if (state is WeatherLoaded) {
                  return _LoadedView(
                    weather: state.weather,
                    history: state.history,
                    fmt: _fmt,
                  );
                }

                if (state is WeatherHistoryLoaded) {
                  return _HistoryOnlyView(
                      history: state.history, fmt: _fmt);
                }

                // WeatherInitial
                return const _EmptyView();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Вспомогательные виджеты
// ──────────────────────────────────────────────────────────────────────────────

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(label: Text(label, style: const TextStyle(fontSize: 12)),
        onPressed: onTap);
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_outlined,
              size: 80, color: Colors.blueGrey.shade200),
          const SizedBox(height: 16),
          Text('Введите название города\nдля получения погоды',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16, color: Colors.blueGrey.shade400)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red)),
          ],
        ),
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  final WeatherModel weather;
  final List<WeatherModel> history;
  final DateFormat fmt;

  const _LoadedView(
      {required this.weather, required this.history, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        _WeatherCard(weather: weather),
        if (history.length > 1) ...[
          const SizedBox(height: 20),
          const Text('История запросов',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...history.skip(1).map((w) => _HistoryTile(w: w, fmt: fmt)),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class _HistoryOnlyView extends StatelessWidget {
  final List<WeatherModel> history;
  final DateFormat fmt;

  const _HistoryOnlyView({required this.history, required this.fmt});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const _EmptyView();
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        const SizedBox(height: 8),
        const Text('История запросов',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...history.map((w) => _HistoryTile(w: w, fmt: fmt)),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ── Карточка текущей погоды ───────────────────────────────────────────────────
class _WeatherCard extends StatelessWidget {
  final WeatherModel weather;
  const _WeatherCard({required this.weather});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [cs.primaryContainer, cs.secondaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Город
            Row(
              children: [
                const Icon(Icons.location_on, size: 20),
                const SizedBox(width: 4),
                Text(weather.city,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text(weather.weatherText,
                style: TextStyle(
                    fontSize: 16, color: Colors.blueGrey.shade600)),
            const SizedBox(height: 16),

            // Температура
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${weather.temperatureC.toStringAsFixed(1)} °C',
                        style: const TextStyle(
                            fontSize: 42, fontWeight: FontWeight.w700)),
                    Text('${weather.temperatureF.toStringAsFixed(1)} °F',
                        style: TextStyle(
                            fontSize: 18, color: Colors.blueGrey.shade500)),
                  ],
                ),
                _InfoColumn(
                  items: [
                    _InfoItem(Icons.water_drop, '${weather.humidity}%'),
                    _InfoItem(Icons.wb_sunny_outlined,
                        'УФ: ${weather.uvIndex.toStringAsFixed(0)}'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),

            // Скорость ветра
            const Text('💨 Скорость ветра',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _WindBadge(
                    value: '${weather.windSpeedMs} м/с',
                    label: 'Метры/сек'),
                _WindBadge(
                    value: '${weather.windSpeedKmh} км/ч',
                    label: 'Км/час'),
                _WindBadge(
                    value: weather.windDirection,
                    label: 'Направление'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoColumn({required this.items});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: items
            .map((i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(i.icon, size: 16),
                      const SizedBox(width: 4),
                      Text(i.text),
                    ],
                  ),
                ))
            .toList(),
      );
}

class _InfoItem {
  final IconData icon;
  final String text;
  const _InfoItem(this.icon, this.text);
}

class _WindBadge extends StatelessWidget {
  final String value;
  final String label;
  const _WindBadge({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade400)),
        ],
      ),
    );
  }
}

// ── Элемент истории ───────────────────────────────────────────────────────────
class _HistoryTile extends StatelessWidget {
  final WeatherModel w;
  final DateFormat fmt;
  const _HistoryTile({required this.w, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(child: Text('${w.temperatureC.round()}°')),
        title: Text(w.city, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${w.weatherText} · 💨 ${w.windSpeedMs} м/с (${w.windSpeedKmh} км/ч)',
          maxLines: 2,
        ),
        trailing: Text(fmt.format(w.fetchedAt),
            style: const TextStyle(fontSize: 11)),
      ),
    );
  }
}
