// lib/screens/developer_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  Future<void> _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось открыть $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('👤 О разработчике'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        children: [
          // Аватар
          Center(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: cs.primaryContainer,
                child: Icon(Icons.person, size: 70, color: cs.primary),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Основная информация
          _InfoCard(
            title: 'Личные данные',
            icon: Icons.badge_outlined,
            children: const [
              _InfoRow(label: 'ФИО', value: 'Калашников А.Н.'),
              _InfoRow(label: 'Группа', value: 'ИВТ-23'),
            ],
          ),
          const SizedBox(height: 16),

          // Контакты
          _InfoCard(
            title: 'Контакты',
            icon: Icons.contacts_outlined,
            children: [
              _InfoRow(
                label: 'GitHub',
                value: 'github.com/Kalashnikov-AN',
                isLink: true,
                onTap: () =>
                    _launchUrl(context, 'https://github.com/Kalashnikov-AN'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const SizedBox(height: 24),

          // Кнопка открыть карту ветров
          ElevatedButton.icon(
            onPressed: () =>
                _launchUrl(context, 'https://www.windy.com'),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Открыть карту ветров Windy'),
            style: ElevatedButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _InfoCard(
      {required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLink;
  final VoidCallback? onTap;

  const _InfoRow({
    required this.label,
    required this.value,
    this.isLink = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(color: Colors.blueGrey.shade400,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: isLink
                ? GestureDetector(
                    onTap: onTap,
                    child: Text(
                      value,
                      style: TextStyle(
                          color: cs.primary,
                          decoration: TextDecoration.underline),
                    ),
                  )
                : Text(value,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
