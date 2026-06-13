import 'package:flutter/material.dart';

import '../services/api_config.dart';
import 'home_screen.dart';

class LoginScreen extends StatelessWidget {
  static const String routeName = '/login';

  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(ApiConfig.appName)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Text(
              'Demo Giriş',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Bu prototipte gerçek kullanıcı doğrulaması yoktur. Demo akışı uygulama ekranlarını göstermek için kullanılır.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo bilgileri',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('Öğrenci No: demo'),
                    const SizedBox(height: 4),
                    const Text('Parola: demo'),
                  ],
                ),
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(
                  context,
                ).pushReplacementNamed(HomeScreen.routeName);
              },
              icon: const Icon(Icons.login),
              label: const Text('Demo ile giriş yap'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
