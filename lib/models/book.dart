class Book {
  final String id;
  final String biblionumber;
  final String title;
  final String author;
  final String isbn;
  final String publisher;
  final int year;
  final String shelfCode;
  final String location;
  final String availabilityStatus;
  final String status;
  final String detailUrl;
  final int copyCount;

  const Book({
    required this.id,
    this.biblionumber = '',
    required this.title,
    required this.author,
    required this.isbn,
    required this.publisher,
    required this.year,
    required this.shelfCode,
    required this.location,
    required this.availabilityStatus,
    this.status = '',
    this.detailUrl = '',
    required this.copyCount,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final availabilityStatus =
        (json['availabilityStatus'] ?? json['status'] ?? '').toString();

    return Book(
      id: (json['id'] ?? '').toString(),
      biblionumber: (json['biblionumber'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      isbn: (json['isbn'] ?? '').toString(),
      publisher: (json['publisher'] ?? '').toString(),
      year: (json['year'] is int)
          ? (json['year'] as int)
          : int.tryParse((json['year'] ?? '0').toString()) ?? 0,
      shelfCode: (json['shelfCode'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      availabilityStatus: availabilityStatus,
      status: (json['status'] ?? availabilityStatus).toString(),
      detailUrl: (json['detailUrl'] ?? '').toString(),
      copyCount: (json['copyCount'] is int)
          ? (json['copyCount'] as int)
          : int.tryParse((json['copyCount'] ?? '0').toString()) ?? 0,
    );
  }
}
