import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/collection/models/reading_entry.dart';
import 'package:reading_tracker/features/collection/models/reading_status.dart';
import 'package:reading_tracker/features/collection/repositories/http_reading_repository.dart';

import '../support/memory_token_store.dart';

void main() {
  const draft = ReadingEntry(
    id: '',
    bookId: '/works/OL123W',
    title: 'Dune',
    status: ReadingStatus.reading,
    pagesRead: 15,
    totalPages: 200,
  );

  test(
    'GET, POST, PUT and DELETE use correct server paths and bearer token',
    () async {
      final requests = <http.Request>[];
      final tokens = MemoryTokenStore()..value = 'demo-token';
      final repo = HttpReadingRepository(
        api: ApiClient(
          MockClient((req) async {
            requests.add(req);
            if (req.method == 'GET') return http.Response('[]', 200);
            if (req.method == 'POST') {
              final body = jsonDecode(req.body) as Map<String, dynamic>;
              return http.Response(jsonEncode({...body, 'id': '7'}), 201);
            }
            if (req.method == 'PUT') return http.Response(req.body, 200);
            if (req.method == 'DELETE') return http.Response('', 204);
            return http.Response('', 500);
          }),
          host: 'test.mockapi.io',
          basePath: '/api/v1',
          tokens: tokens,
        ),
      );
      final created = await repo.create(draft);
      expect(created.id, '7');
      final updated = await repo.update(created.copyWith(pagesRead: 55));
      expect(updated.pagesRead, 55);
      await repo.delete(created.id);
      expect(requests.map((r) => r.method), ['GET', 'POST', 'PUT', 'DELETE']);
      expect(requests[1].url.path, '/api/v1/reading_entries');
      expect(requests[2].url.path, '/api/v1/reading_entries/7');
      expect(requests[1].headers['authorization'], 'Bearer demo-token');
    },
  );

  test('404 returns null for an absent item', () async {
    final repo = HttpReadingRepository(
      api: ApiClient(
        MockClient((_) async => http.Response('', 404)),
        host: 'test.mockapi.io',
        tokens: MemoryTokenStore(),
      ),
    );
    expect(await repo.getById('99'), isNull);
  });

  test('incorrect JSON fields surface as BadResponseException', () async {
    final repo = HttpReadingRepository(
      api: ApiClient(
        MockClient((_) async => http.Response('[{"id":19}]', 200)),
        host: 'test.mockapi.io',
        tokens: MemoryTokenStore(),
      ),
    );
    expect(repo.getAll(), throwsA(isA<BadResponseException>()));
  });
}
