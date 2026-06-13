import 'package:flutter/material.dart';

import '../models/loan.dart';
import '../services/api_service.dart';
import '../widgets/status_badge.dart';

class MyLoansScreen extends StatefulWidget {
  static const String routeName = '/me/loans';

  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  final _api = ApiService();
  late Future<List<Loan>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchLoans();
  }

  void _retry() {
    setState(() {
      _future = _api.fetchLoans();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Ödünçlerim')),
      body: FutureBuilder<List<Loan>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Semantics(
                label: 'Ödünç kayıtları yükleniyor',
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

          final loans = snapshot.data ?? const [];
          if (loans.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Gösterilecek ödünç kaydı bulunamadı.',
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
            itemCount: loans.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final loan = loans[index];
              final status = _dueStatus(loan.dueAt);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.book.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loan.book.author,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          StatusBadge(
                            label: 'Teslim: ${_formatDate(loan.dueAt)}',
                            color: status.color,
                            icon: status.icon,
                          ),
                          StatusBadge(
                            label: status.label,
                            color: status.color,
                            icon: status.icon,
                          ),
                        ],
                      ),
                    ],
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
    return 'Bu ekran prototip sürümünde gösterim amaçlıdır. Gerçek Koha ödünç entegrasyonu tamamlandığında canlı veriler gösterilecektir.';
  }
  if (error is KohaSearchTimeoutException) {
    return 'İstek zaman aşımına uğradı. Tekrar deneyin.';
  }
  if (error is BackendUnreachableException) {
    return 'Backend API bağlantısı kurulamadı.';
  }
  return 'Ödünç bilgileri alınamadı. Backend API bağlantısını kontrol edin.';
}

String _formatDate(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

({String label, Color color, IconData icon}) _dueStatus(DateTime dueAt) {
  final now = DateTime.now();
  final days = dueAt.difference(now).inDays;
  if (days < 0) {
    return (label: 'Gecikmiş', color: Colors.red, icon: Icons.error);
  }
  if (days <= 3) {
    return (label: 'Yaklaşıyor', color: Colors.orange, icon: Icons.schedule);
  }
  return (label: 'Zamanında', color: Colors.green, icon: Icons.check_circle);
}
