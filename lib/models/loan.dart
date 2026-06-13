import 'book.dart';

class Loan {
  final String id;
  final Book book;
  final DateTime borrowedAt;
  final DateTime dueAt;

  const Loan({
    required this.id,
    required this.book,
    required this.borrowedAt,
    required this.dueAt,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    final bookJson = json['book'];
    if (bookJson is! Map) {
      throw const FormatException('Loan.book is missing');
    }

    return Loan(
      id: (json['id'] ?? '').toString(),
      book: Book.fromJson(bookJson.cast<String, dynamic>()),
      borrowedAt: DateTime.parse((json['borrowedAt'] ?? '').toString()),
      dueAt: DateTime.parse((json['dueAt'] ?? '').toString()),
    );
  }
}
