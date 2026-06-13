import 'package:flutter/material.dart';

import '../services/api_config.dart';

class SecurityInfoScreen extends StatelessWidget {
  static const String routeName = '/security';

  const SecurityInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(ApiConfig.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Güvenlik ve MobSF',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          _BulletCard(
            title: 'APK içinde gerçek secret yok',
            body:
                'Mobil uygulamaya gerçek API anahtarı, parola, token veya OAuth client secret eklenmez.',
          ),
          _BulletCard(
            title: 'Koha bilgileri backend tarafında',
            body:
                'Koha bağlantı bilgileri yalnızca backend `.env` dosyasında tutulur ve APK içine taşınmaz.',
          ),
          _BulletCard(
            title: 'MobSF tarama planı',
            body:
                'Release APK, gereksiz izinler, hardcoded secret ve riskli Android ayarları için MobSF ile incelenebilir.',
          ),
          _BulletCard(
            title: 'Gereksiz izinlerden kaçınma',
            body:
                'Prototip yalnızca ağ erişimi için gerekli Android iznini kullanır; WebView veya gereksiz servis eklenmemiştir.',
          ),
          _BulletCard(
            title: 'Prototip sınırı',
            body:
                'Rezervasyon, gerçek kullanıcı ödünçleri ve bildirimler gösterim amaçlıdır; Koha üzerinde işlem yapılmış gibi sunulmaz.',
          ),
        ],
      ),
    );
  }
}

class _BulletCard extends StatelessWidget {
  final String title;
  final String body;

  const _BulletCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
