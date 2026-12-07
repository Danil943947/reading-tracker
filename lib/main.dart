import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/cache/file_book_cache.dart';
import 'core/env.dart';
import 'core/storage/secure_token_store.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/repositories/fake_auth_repository.dart';
import 'features/catalogue/providers/book_provider.dart';
import 'features/catalogue/repositories/book_repository.dart';
import 'features/catalogue/repositories/fake_book_repository.dart';
import 'features/catalogue/repositories/http_book_repository.dart';
import 'features/collection/models/reading_status.dart';
import 'features/collection/providers/reading_provider.dart';
import 'features/collection/repositories/fake_reading_repository.dart';
import 'features/collection/repositories/http_reading_repository.dart';
import 'features/collection/repositories/reading_repository.dart';
import 'features/profile/providers/settings_provider.dart';
import 'features/profile/repositories/preferences_settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final tokens = SecureTokenStore(const FlutterSecureStorage());
  final auth = AuthProvider(repository: FakeAuthRepository(), tokens: tokens);
  final settings = SettingsProvider(PreferencesSettingsRepository(prefs));
  await Future.wait([auth.restoreSession(), settings.initialize()]);

  // This composition root is the only place choosing HTTP vs deterministic fakes.
  final BookRepository catalogue;
  final ReadingRepository collection;
  if (Env.useFakes) {
    catalogue = FakeBookRepository();
    collection = FakeReadingRepository(preferences: prefs);
  } else {
    final crudUri = Env.crudBaseUri;
    catalogue = HttpBookRepository(
      api: ApiClient.withDefaultClient(host: Env.host, tokens: tokens),
      cache: const FileBookCache(),
    );
    collection = HttpReadingRepository(
      api: ApiClient.withDefaultClient(
        host: crudUri.host,
        basePath: crudUri.path,
        tokens: tokens,
        onUnauthorized: auth.expireSession,
      ),
    );
  }

  final reading = ReadingProvider(repository: collection, catalogue: catalogue);
  for (final status in ReadingStatus.values) {
    if (settings.defaultFilter == status.name) reading.setFilter(status);
  }
  if (auth.isSignedIn) await reading.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BookProvider(repository: catalogue),
        ),
        ChangeNotifierProvider.value(value: reading),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const ReadingTrackerApp(),
    ),
  );
}
