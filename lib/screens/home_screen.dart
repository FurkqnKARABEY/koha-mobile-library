import 'package:flutter/material.dart';

import '../services/api_config.dart';
import 'book_search_screen.dart';
import 'my_loans_screen.dart';
import 'notifications_screen.dart';
import 'security_info_screen.dart';

class HomeScreen extends StatelessWidget {
  static const String routeName = '/home';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(ApiConfig.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Ana Sayfa',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Gerçek Koha katalog araması ve demo kullanıcı ekranları.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _NavCard(
            icon: Icons.search,
            title: 'Kitap Ara',
            subtitle: 'Başlık, yazar veya ISBN ile katalogda arama yap',
            onTap: () =>
                Navigator.of(context).pushNamed(BookSearchScreen.routeName),
          ),
          _NavCard(
            icon: Icons.bookmark_added,
            title: 'Ödünçlerim',
            subtitle: 'Prototip ödünç kayıtlarını ve teslim tarihlerini gör',
            onTap: () =>
                Navigator.of(context).pushNamed(MyLoansScreen.routeName),
          ),
          _NavCard(
            icon: Icons.notifications,
            title: 'Bildirimler',
            subtitle: 'Demo hatırlatmaları ve prototip bilgilendirmeleri',
            onTap: () =>
                Navigator.of(context).pushNamed(NotificationsScreen.routeName),
          ),
          _NavCard(
            icon: Icons.verified_user,
            title: 'Güvenlik',
            subtitle: 'MobSF hazırlığı ve gizli bilgi yaklaşımı',
            onTap: () =>
                Navigator.of(context).pushNamed(SecurityInfoScreen.routeName),
          ),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
