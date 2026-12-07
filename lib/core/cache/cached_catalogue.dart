import '../../features/catalogue/models/book.dart';

/// Last successful query, retained with the timestamp for the stale banner.
class CachedCatalogue {
  const CachedCatalogue({
    required this.query,
    required this.savedAt,
    required this.books,
  });
  final String query;
  final DateTime savedAt;
  final List<Book> books;

  factory CachedCatalogue.fromJson(Map<String, dynamic> json) =>
      CachedCatalogue(
        query: json['query'] as String,
        savedAt: DateTime.parse(json['savedAt'] as String),
        books: (json['books'] as List<dynamic>)
            .map((item) => Book.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    'query': query,
    'savedAt': savedAt.toIso8601String(),
    'books': books.map((book) => book.toJson()).toList(),
  };
}
