import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/models/book.dart';
import 'package:reading_tracker/features/catalogue/repositories/book_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/core/state/load_status.dart';
import 'package:reading_tracker/features/catalogue/repositories/fake_book_repository.dart';
import 'package:reading_tracker/features/collection/models/reading_entry.dart';
import 'package:reading_tracker/features/collection/models/reading_status.dart';
import 'package:reading_tracker/features/collection/providers/reading_provider.dart';
import 'package:reading_tracker/features/collection/repositories/fake_reading_repository.dart';
import 'package:reading_tracker/core/api/api_exception.dart';

void main() {
  late FakeReadingRepository repository;
  late ReadingProvider provider;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repository = FakeReadingRepository(
      preferences: prefs,
      delay: Duration.zero,
    );
    provider = ReadingProvider(
      repository: repository,
      catalogue: FakeBookRepository(delay: Duration.zero),
    );
  });
  tearDown(() => provider.dispose());
  test('loaded collection has computed statistics', () async {
    await provider.load();
    expect(provider.status, LoadStatus.data);
    expect(provider.totalBooks, 2);
    expect(provider.completedBooks, 1);
    expect(provider.readingBooks, 1);
  });
  test('filter shows only selected status', () async {
    await provider.load();
    provider.setFilter(ReadingStatus.completed);
    expect(provider.visibleItems.length, 1);
  });
  test('save triggers repository and refresh', () async {
    await provider.load();
    const entry = ReadingEntry(
      id: '',
      bookId: '/works/OL893415W',
      title: 'Dune',
      status: ReadingStatus.wantToRead,
      pagesRead: 0,
      totalPages: 400,
    );
    expect(await provider.save(entry, editing: false), isNotNull);
    expect(provider.totalBooks, 3);
  });
  test('repository failure becomes error state', () async {
    repository.shouldFail = true;
    await provider.load();
    expect(provider.status, LoadStatus.error);
  });
  test('shelf survives a metadata-only catalogue outage', () async {
    final shelf = ReadingProvider(
      repository: repository,
      catalogue: _OfflineCatalogue(),
    );
    addTearDown(shelf.dispose);
    await shelf.load();
    expect(shelf.status, LoadStatus.data);
    expect(shelf.totalBooks, 2);
    expect(shelf.items.every((item) => item.book == null), isTrue);
    expect(shelf.items.first.title, isNotEmpty);
  });

  test('joins each saved entry by its exact work ID', () async {
    final joined = ReadingProvider(
      repository: repository,
      catalogue: _LookupOnlyCatalogue(),
    );
    addTearDown(joined.dispose);
    await joined.load();
    expect(joined.items, isNotEmpty);
    expect(joined.items.first.book, isNotNull);
    expect(joined.items.first.book?.id, joined.items.first.entry.bookId);
  });

}

class _LookupOnlyCatalogue implements BookRepository {
  @override
  bool get lastResultStale => false;

  @override
  Future<List<Book>> searchBooks(String query) async {
    throw const NoConnectionException();
  }

  @override
  Future<Book?> getBookById(String id) async {
    return Book(id: id, title: 'Resolved from work ID');
  }
}

class _OfflineCatalogue implements BookRepository {
  @override
  bool get lastResultStale => false;

  @override
  Future<List<Book>> searchBooks(String query) async {
    throw const NoConnectionException();
  }

  @override
  Future<Book?> getBookById(String id) async {
    throw const NoConnectionException();
  }
}
