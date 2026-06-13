import 'package:flutter/material.dart';

import '../models/book.dart';
import 'status_badge.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({super.key, required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _statusBadge(book.availabilityStatus);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 60,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.menu_book,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title.isEmpty ? 'Başlıksız kayıt' : book.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author.isEmpty ? 'Yazar bilgisi yok' : book.author,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          label: status.label,
                          color: status.color,
                          icon: status.icon,
                        ),
                        if (book.isbn.isNotEmpty)
                          Text(
                            'ISBN: ${book.isbn}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    if (book.biblionumber.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Bibliyo no: ${book.biblionumber}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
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
