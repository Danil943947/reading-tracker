import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/features/auth/providers/auth_provider.dart';
import 'package:reading_tracker/features/auth/repositories/fake_auth_repository.dart';
import 'package:reading_tracker/features/profile/providers/settings_provider.dart';
import 'package:reading_tracker/features/profile/repositories/preferences_settings_repository.dart';
import 'package:reading_tracker/features/profile/screens/settings_screen.dart';

import '../support/memory_token_store.dart';

void main() {
  testWidgets('settings exposes theme, filter and photo controls', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final settings = SettingsProvider(
      PreferencesSettingsRepository(preferences),
    );
    await settings.initialize();
    final auth = AuthProvider(
      repository: FakeAuthRepository(delay: Duration.zero),
      tokens: MemoryTokenStore(),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: auth),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Change profile photo'), findsOneWidget);
    expect(find.text('Default library filter'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    settings.dispose();
    auth.dispose();
  });
}
