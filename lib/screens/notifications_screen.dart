import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/api_service.dart';

class NotificationsScreen extends StatefulWidget {
  static const String routeName = '/me/notifications';

  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _api = ApiService();
  late Future<List<AppNotification>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchNotifications();
  }

  void _retry() {
    setState(() {
      _future = _api.fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Bildirimler')),
      body: FutureBuilder<List<AppNotification>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Semantics(
                label: 'Bildirimler yükleniyor',
                child: const CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.wifi_off,
                      size: 42,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage(snapshot.error),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tekrar dene'),
                    ),
                  ],
                ),
              ),
            );
          }

          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Gösterilecek bildirim bulunamadı.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final icon = _iconForType(item.type);
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: Icon(icon),
                  ),
                  title: Text(
                    item.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(item.message),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

String _errorMessage(Object? error) {
  if (error is BackendHttpException && error.statusCode == 501) {
    return 'Bu ekran prototip sürümünde gösterim amaçlıdır. Gerçek Koha bildirim entegrasyonu tamamlandığında canlı veriler gösterilecektir.';
  }
  if (error is KohaSearchTimeoutException) {
    return 'İstek zaman aşımına uğradı. Tekrar deneyin.';
  }
  if (error is BackendUnreachableException) {
    return 'Backend API bağlantısı kurulamadı.';
  }
  return 'Bildirimler alınamadı. Backend API bağlantısını kontrol edin.';
}

IconData _iconForType(String type) {
  switch (type) {
    case 'overdue':
      return Icons.error;
    case 'return_reminder':
      return Icons.notifications_active;
    case 'reservation':
      return Icons.bookmark;
    default:
      return Icons.info;
  }
}
