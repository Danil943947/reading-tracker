import '../models/book.dart';

abstract interface class BookRepository {
  Future<List<Book>> searchBooks(String query);
  Future<Book?> getBookById(String id);

  /// True only when the last search returned a file cache after a network failure.
  bool get lastResultStale;
}
