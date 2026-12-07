import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/repositories/http_book_repository.dart';

import '../support/memory_book_cache.dart';
import '../support/memory_token_store.dart';

void main() {
  test(
    'remote search uses Open Library query and stores the last good result',
    () async {
      Uri? requested;
      final cache = MemoryBookCache();
      final repo = HttpBookRepository(
        api: ApiClient(
          MockClient((request) async {
            requested = request.url;
            return http.Response(
              jsonEncode({
                'docs': [
                  {
                    'key': '/works/OL123W',
                    'title': 'Dune',
                    'author_name': ['Frank Herbert'],
                    'cover_i': 981,
                    'first_publish_year': 1965,
                  },
                ],
              }),
              200,
            );
          }),
          host: 'openlibrary.org',
          tokens: MemoryTokenStore(),
        ),
        cache: cache,
      );
      final books = await repo.searchBooks('Dune');
      expect(requested?.queryParameters['q'], 'Dune');
      expect(books.single.title, 'Dune');
      expect(books.single.author, 'Frank Herbert');
      expect(books.single.coverUrl, contains('981-M.jpg'));
      expect(repo.lastResultStale, false);
      expect(cache.saved?.query, 'Dune');
    },
  );

  test('offline search shows saved results only for matching query', () async {
    var online = true;
    final repo = HttpBookRepository(
      api: ApiClient(
        MockClient((_) async {
          if (!online) throw const SocketException('offline');
          return http.Response(
            '{"docs":[{"key":"/works/OL123W","title":"Dune"}]}',
            200,
          );
        }),
        host: 'openlibrary.org',
        tokens: MemoryTokenStore(),
      ),
      cache: MemoryBookCache(),
    );
    expect((await repo.searchBooks('Dune')).single.title, 'Dune');
    online = false;
    expect((await repo.searchBooks('Dune')).length, 1);
    expect(repo.lastResultStale, true);
    expect(
      repo.searchBooks('Not in cache'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('bad remote payload reports a field-specific error', () async {
    final repo = HttpBookRepository(
      api: ApiClient(
        MockClient((_) async => http.Response('{"docs":{}}', 200)),
        host: 'openlibrary.org',
        tokens: MemoryTokenStore(),
      ),
      cache: MemoryBookCache(),
    );
    expect(repo.searchBooks('Dune'), throwsA(isA<BadResponseException>()));
  });

  test('details are fetched from work JSON', () async {
    final repo = HttpBookRepository(
      api: ApiClient(
        MockClient((request) async {
          expect(request.url.path, '/works/OL123W.json');
          return http.Response(
            '{"key":"/works/OL123W","title":"Dune","description":{"value":"Story"}}',
            200,
          );
        }),
        host: 'openlibrary.org',
        tokens: MemoryTokenStore(),
      ),
      cache: MemoryBookCache(),
    );
    expect((await repo.getBookById('/works/OL123W'))?.description, 'Story');
  });
  test('getBookById returns null for deleted work', () async {
    final repo = HttpBookRepository(
      api: ApiClient(
        MockClient((_) async => http.Response('{}', 404)),
        host: 'openlibrary.org',
        tokens: MemoryTokenStore(),
      ),
      cache: MemoryBookCache(),
    );
    expect(await repo.getBookById('/works/OL123W'), isNull);
  });

}
