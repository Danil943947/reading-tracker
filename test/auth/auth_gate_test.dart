import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/app.dart';
import 'package:reading_tracker/features/auth/providers/auth_provider.dart';
import 'package:reading_tracker/features/auth/repositories/fake_auth_repository.dart';
import 'package:reading_tracker/features/catalogue/providers/book_provider.dart';
import 'package:reading_tracker/features/catalogue/repositories/fake_book_repository.dart';
import 'package:reading_tracker/features/collection/providers/reading_provider.dart';
import 'package:reading_tracker/features/collection/repositories/fake_reading_repository.dart';
import 'package:reading_tracker/features/profile/providers/settings_provider.dart';
import 'package:reading_tracker/features/profile/repositories/preferences_settings_repository.dart';

import '../support/memory_token_store.dart';

void main() {
  testWidgets('auth gate navigates from login to catalogue and back', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final catalogue = FakeBookRepository(delay: Duration.zero);
    final auth = AuthProvider(
      repository: FakeAuthRepository(delay: Duration.zero),
      tokens: MemoryTokenStore(),
    );
    final settings = SettingsProvider(
      PreferencesSettingsRepository(preferences),
    );
    await settings.initialize();
    await auth.restoreSession();
    final books = BookProvider(repository: catalogue);
    final library = ReadingProvider(
      repository: FakeReadingRepository(
        preferences: preferences,
        delay: Duration.zero,
      ),
      catalogue: catalogue,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: books),
          ChangeNotifierProvider.value(value: library),
        ],
        child: const ReadingTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    await auth.login('reader@example.com', 'password123');
    await tester.pumpAndSettle();
    expect(find.text('Discover books'), findsOneWidget);
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
    settings.dispose();
    books.dispose();
    library.dispose();
  });
}
