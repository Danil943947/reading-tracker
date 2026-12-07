import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';

import '../support/memory_token_store.dart';

void main() {
  test('401 triggers session invalidation before propagating error', () async {
    final tokens = MemoryTokenStore()..value = 'old-token';
    var called = 0;
    final api = ApiClient(
      MockClient((_) async => http.Response('', 401)),
      host: 'test.mockapi.io',
      tokens: tokens,
      onUnauthorized: () async {
        called++;
        await tokens.deleteToken();
      },
    );
    await expectLater(
      api.getJson('/reading_entries', authenticated: true),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(called, 1);
    expect(tokens.value, isNull);
  });
}
