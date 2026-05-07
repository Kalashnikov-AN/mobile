// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_theme.dart';
import 'cubits/weather_cubit.dart';
import 'cubits/calculator_cubit.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'services/weather_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => storageService),
        RepositoryProvider(create: (_) => WeatherService()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (ctx) => WeatherCubit(
              weatherService: ctx.read<WeatherService>(),
              storageService: ctx.read<StorageService>(),
            ),
          ),
          BlocProvider(
            create: (ctx) => CalculatorCubit(
              storageService: ctx.read<StorageService>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Weather App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
