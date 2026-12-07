# Android v1.0.0: exact macOS steps

## 1. Verify project

From the folder containing `pubspec.yaml`:

```bash
flutter doctor -v
flutter pub get
dart format lib test
flutter analyze
flutter test
bash tool/check_layers.sh
flutter run --dart-define-from-file=env/prod.json
```

These checks have **not** been executed in the ZIP authoring environment (Flutter SDK unavailable). Save the actual logs for submission.

## 2. Android Studio / SDK

Install Android Studio, then Android SDK, Android SDK Platform Tools and an Android emulator. Run `flutter doctor -v` again. For a quick smoke test use `flutter emulators` and `flutter run -d <emulator-id> --dart-define-from-file=env/prod.json`.

## 3. Generate a private signing key locally

Run from the project root. Remember the passwords; never share them in chat, GitHub or this ZIP.

```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks \
  -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` yourself (it is ignored by Git):

```properties
storePassword=REPLACE_WITH_STORE_PASSWORD
keyPassword=REPLACE_WITH_KEY_PASSWORD
keyAlias=upload
storeFile=upload-keystore.jks
```

The Gradle script intentionally does not fall back to the debug signing key. Release builds will not work until the local key is configured.

## 4. Build arm64 release APK with symbols

```bash
mkdir -p release-symbols/v1.0.0
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=release-symbols/v1.0.0 \
  --dart-define-from-file=env/prod.json
```

Expected APK filename: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Copy it to a safe path as `reading-tracker-v1.0.0-arm64.apk`; **keep the corresponding symbols** privately for crash analysis. Verify signing certificate locally:

```bash
# Inspect the key used for signing (you will be asked for the password):
keytool -list -v -keystore android/app/upload-keystore.jks -alias upload
# If Android SDK build-tools apksigner is on PATH, inspect APK signature:
apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

For the **real-backend** variant first copy `env/real.example.json` to `env/real.json`, edit its URL to the actual MockAPI base URL, run fake/real checks separately, then rebuild with `--dart-define-from-file=env/real.json`. Never use the example URL unchanged.

## 5. Manual QA / release

Check login, search, details, CRUD, offline stale cache, restart persistence, photo permissions, narrow/wide width, dark mode, and About version. Capture real screenshots and a short screen recording. Install APK from file on a physical Android phone and use mobile data, unless the instructor explicitly permits emulator evidence.

Publish the **actual** `v1.0.0` tag / GitHub Release only after the APK has been built, signed, installed and reviewed. Do not claim a release exists before publishing. Preserve repository history; the later `v1.1.0` must have real code changes and a bumped version.

Official signing guide: https://docs.flutter.dev/deployment/android
