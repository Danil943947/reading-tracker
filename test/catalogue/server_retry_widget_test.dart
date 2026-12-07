import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/features/catalogue/providers/book_provider.dart';
import 'package:reading_tracker/features/catalogue/repositories/http_book_repository.dart';
import 'package:reading_tracker/features/catalogue/screens/catalogue_screen.dart';

import '../support/memory_book_cache.dart';
import '../support/memory_token_store.dart';

void main() {
  testWidgets('503 shows status and Retry restores catalogue data', (
    tester,
  ) async {
    var fail = true;
    final repository = HttpBookRepository(
      api: ApiClient(
        MockClient(
          (_) async => fail
              ? http.Response('', 503)
              : http.Response(
                  '{"docs":[{"key":"/works/OL123W","title":"Dune"}]}',
                  200,
                ),
        ),
        host: 'openlibrary.org',
        tokens: MemoryTokenStore(),
      ),
      cache: MemoryBookCache(),
    );
    final provider = BookProvider(repository: repository);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Server error 503'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
