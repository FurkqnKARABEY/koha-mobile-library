import 'package:flutter/material.dart';

import '../models/book.dart';
import '../widgets/status_badge.dart';

class BookDetailArgs {
  final Book book;
  const BookDetailArgs(this.book);
}

class BookDetailScreen extends StatelessWidget {
  static const String routeName = '/books/detail';

  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _statusBadge(book.availabilityStatus);
    final details = <({String label, String value, IconData icon})>[
      (label: 'ISBN', value: book.isbn, icon: Icons.qr_code),
      (
        label: 'Bibliyo numarası',
        value: book.biblionumber,
        icon: Icons.confirmation_number,
      ),
      (label: 'Yayıncı', value: book.publisher, icon: Icons.business),
      (
        label: 'Yıl',
        value: book.year > 0 ? book.year.toString() : '',
        icon: Icons.calendar_today,
      ),
      (label: 'Raf kodu', value: book.shelfCode, icon: Icons.shelves),
      (label: 'Konum', value: book.location, icon: Icons.location_on),
      (
        label: 'Kopya sayısı',
        value: book.copyCount > 0 ? book.copyCount.toString() : '',
        icon: Icons.library_books,
      ),
      (label: 'Koha bağlantısı', value: book.detailUrl, icon: Icons.link),
    ].where((item) => item.value.trim().isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Kitap Detayı')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 66,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.menu_book,
                      color: theme.colorScheme.onPrimaryContainer,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    book.title.isEmpty ? 'Başlıksız kayıt' : book.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.author.isEmpty ? 'Yazar bilgisi yok' : book.author,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  StatusBadge(
                    label: status.label,
                    color: status.color,
                    icon: status.icon,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Kayıt bilgileri',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (details.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Bu kayıt için ek bilgi bulunamadı.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...details.map(
              (item) => _InfoTile(
                label: item.label,
                value: item.value,
                icon: item.icon,
              ),
            ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.bookmark_add,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Bu özellik prototip sürümünde gösterim amaçlıdır. Gerçek Koha rezervasyon işlemi oluşturmaz.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

({String label, Color color, IconData icon}) _statusBadge(String status) {
  final normalized = status.trim().toLowerCase();
  if (normalized.contains('available')) {
    return (label: 'Mevcut', color: Colors.green, icon: Icons.check_circle);
  }
  if (normalized.contains('limited')) {
    return (label: 'Sınırlı', color: Colors.orange, icon: Icons.timelapse);
  }
  if (normalized.contains('checked')) {
    return (label: 'Ödünçte', color: Colors.red, icon: Icons.cancel);
  }
  return (
    label: status.trim().isEmpty ? 'Durum bilinmiyor' : status,
    color: Colors.blueGrey,
    icon: Icons.info,
  );
}
