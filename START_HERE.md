# Start here — Reading Tracker v1.0.0 source

1. Unzip the project folder and open **the folder with `pubspec.yaml`** in VS Code.
2. Run `flutter pub get`, `dart format lib test`, `flutter analyze`, `flutter test`.
3. Start the offline app: `flutter run --dart-define-from-file=env/prod.json`.
4. Sign in: `reader@example.com` / `password123`.
5. Test search, book details, add/edit/delete in My Library, stats, theme, photo, sign out and restart.
6. For real API: create MockAPI as in `docs/mockapi_setup.md`, copy `env/real.example.json` to `env/real.json`, edit the HTTPS URL and run with `--dart-define-from-file=env/real.json`.
7. When tests are clean, follow `docs/release_steps_mac.md` to generate a local keystore and produce a signed arm64 APK. Never send passwords to ChatGPT.
8. Tick the 14 evidence boxes in `docs/release_checklist.md` only as you verify each.

**IMPORTANT:** This ZIP contains the full source tree for a v1.0.0 candidate, **not a compiled APK or a published GitHub Release**. Flutter/Dart were unavailable during archive assembly, so local verification is mandatory before calling it final.
