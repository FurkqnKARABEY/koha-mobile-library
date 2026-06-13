import '../models/app_notification.dart';
import '../models/book.dart';
import '../models/loan.dart';

class MockLibraryService {
  const MockLibraryService();

  List<Book> getBooks() {
    return const [
      Book(
        id: 'b1',
        title: 'Clean Code',
        author: 'Robert C. Martin',
        isbn: '9780132350884',
        publisher: 'Prentice Hall',
        year: 2008,
        shelfCode: 'CS-005',
        location: 'Main Library - 2nd Floor',
        availabilityStatus: 'Available',
        copyCount: 3,
      ),
      Book(
        id: 'b2',
        title: 'Design Patterns',
        author: 'Erich Gamma, Richard Helm, Ralph Johnson, John Vlissides',
        isbn: '9780201633610',
        publisher: 'Addison-Wesley',
        year: 1994,
        shelfCode: 'CS-020',
        location: 'Main Library - 2nd Floor',
        availabilityStatus: 'Limited',
        copyCount: 1,
      ),
      Book(
        id: 'b3',
        title: 'Introduction to Algorithms',
        author:
            'Thomas H. Cormen, Charles E. Leiserson, Ronald L. Rivest, Clifford Stein',
        isbn: '9780262046305',
        publisher: 'MIT Press',
        year: 2022,
        shelfCode: 'CS-030',
        location: 'Main Library - 1st Floor',
        availabilityStatus: 'Checked out',
        copyCount: 2,
      ),
      Book(
        id: 'b4',
        title: 'Flutter in Action',
        author: 'Eric Windmill',
        isbn: '9781617296147',
        publisher: 'Manning',
        year: 2020,
        shelfCode: 'MOB-010',
        location: 'Engineering Library - Shelf A3',
        availabilityStatus: 'Available',
        copyCount: 4,
      ),
      Book(
        id: 'b5',
        title: 'The Pragmatic Programmer',
        author: 'Andrew Hunt, David Thomas',
        isbn: '9780135957059',
        publisher: 'Addison-Wesley',
        year: 2019,
        shelfCode: 'CS-008',
        location: 'Main Library - 2nd Floor',
        availabilityStatus: 'Available',
        copyCount: 2,
      ),
    ];
  }

  Book? getBookById(String id) {
    for (final book in getBooks()) {
      if (book.id == id) return book;
    }
    return null;
  }

  List<Book> searchBooks(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return getBooks();

    return getBooks()
        .where((book) {
          return book.title.toLowerCase().contains(trimmed) ||
              book.author.toLowerCase().contains(trimmed) ||
              book.isbn.toLowerCase().contains(trimmed);
        })
        .toList(growable: false);
  }

  List<Loan> getMyLoans() {
    final books = getBooks();
    final now = DateTime.now();
    return [
      Loan(
        id: 'l1',
        book: books[0],
        borrowedAt: now.subtract(const Duration(days: 10)),
        dueAt: now.add(const Duration(days: 2)),
      ),
      Loan(
        id: 'l2',
        book: books[1],
        borrowedAt: now.subtract(const Duration(days: 20)),
        dueAt: now.subtract(const Duration(days: 3)),
      ),
      Loan(
        id: 'l3',
        book: books[3],
        borrowedAt: now.subtract(const Duration(days: 3)),
        dueAt: now.add(const Duration(days: 12)),
      ),
    ];
  }

  List<AppNotification> getMyNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        title: 'Teslim hatırlatması',
        message:
            '"Clean Code" kitabının teslim tarihine 2 gün kaldı. Lütfen zamanında teslim edin veya yenileyin.',
        createdAt: now.subtract(const Duration(hours: 4)),
        type: 'return_reminder',
      ),
      AppNotification(
        id: 'n2',
        title: 'Gecikmiş ödünç uyarısı',
        message:
            '"Design Patterns" kitabının teslim tarihi geçti. Lütfen en kısa sürede teslim edin.',
        createdAt: now.subtract(const Duration(days: 1)),
        type: 'overdue',
      ),
      AppNotification(
        id: 'n3',
        title: 'Rezervasyon bilgilendirmesi',
        message:
            'Rezervasyon özelliği bu prototipte gösterim amaçlıdır ve gerçek Koha işlemi oluşturmaz.',
        createdAt: now.subtract(const Duration(days: 3)),
        type: 'reservation',
      ),
    ];
  }
}
