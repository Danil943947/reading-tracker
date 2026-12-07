import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/features/profile/providers/settings_provider.dart';
import 'package:reading_tracker/features/profile/repositories/preferences_settings_repository.dart';

void main() {
  test(
    'photo path and theme persist after recreating settings provider',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = PreferencesSettingsRepository(preferences);
      final first = SettingsProvider(repository);
      await first.initialize();
      await first.setTheme(ThemeMode.dark);
      await first.setProfilePhoto('/documents/avatar.jpg');
      final restored = SettingsProvider(repository);
      await restored.initialize();
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.photoPath, '/documents/avatar.jpg');
      first.dispose();
      restored.dispose();
    },
  );
}
