import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'test',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyScreen(),
    );
  }
}

class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калашников Андрей Николаевич'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Выравнивание строк по центру экрана
          children: [
            // Первая строка: равномерное распределение свободного места
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Icon(Icons.home, size: 50, color: Colors.blue),
                Icon(Icons.star, size: 50, color: Colors.orange),
                Icon(Icons.favorite, size: 50, color: Colors.red),
              ],
            ),
            const SizedBox(height: 40), // Отступ между строками

            // Вторая строка: крайние элементы прижаты к краям
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Icon(Icons.person, size: 50, color: Colors.green),
                Icon(Icons.settings, size: 50, color: Colors.grey),
                Icon(Icons.camera_alt, size: 50, color: Colors.purple),
              ],
            ),
            const SizedBox(height: 40),
            const SizedBox(height: 40),

            // Третья строка: свободное место распределяется вокруг элементов
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Icon(Icons.email, size: 50, color: Colors.teal),
                Icon(Icons.phone, size: 50, color: Colors.amber),
                Icon(Icons.map, size: 50, color: Colors.indigo),
              ],
            ),
          ],
        ),
      ),
    );
  }
}