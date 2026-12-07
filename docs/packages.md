# Dependency assessment — Reading Tracker v1.0.0

Source versions are those **resolved in `pubspec.lock`**, not just the ranges in `pubspec.yaml`. Current package details can be checked on https://pub.dev/packages/<package>. Exact publication **calendar dates** for every pinned package are not independently established here; verify them on pub.dev before claiming R33 complete. Avoid silently upgrading major versions during the finalization.

| Package | Resolved | Publisher | Platforms / compatibility | Purpose and trade-off | Important dependencies |
| --- | --- | --- | --- | --- | --- |
| [`http`](https://pub.dev/packages/http/versions/1.6.0) | `1.6.0` | dart.dev | Pure Dart, Android/iOS/macOS/desktop | HTTPS REST client and injectable MockClient. Simple, testable; needs an ApiClient wrapper. | async, collection, http_parser, meta, web |
| [`provider`](https://pub.dev/packages/provider/versions/6.1.5%2B1) | `6.1.5+1` | dash-overflow.net | All Flutter platforms | ChangeNotifier injection; watch/read/select. Small dependency; requires explicit lifecycle management. | collection, nested, flutter |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences/versions/2.5.6) | `2.5.6` | flutter.dev | Android, iOS, macOS, Linux, Windows, web | Save theme, filter and offline demo shelf. Convenient settings; not for secrets. | platform-specific shared_preferences implementations |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage/versions/9.2.4) | `9.2.4` | steenbakker.dev | Android, iOS, macOS, Linux, Windows, web (platform dependent) | Store fake login token via platform secure storage. Secure API; requires platform setup and migration care. | platform-specific plugins; cryptography/OS key store |
| [`url_launcher`](https://pub.dev/packages/url_launcher/versions/6.3.3) | `6.3.3` | flutter.dev | Android, iOS, macOS, Linux, Windows, web | Open book on Open Library in external browser. Convenient external intents; needs fallback if no handler. | platform-specific url_launcher plugins |
| [`package_info_plus`](https://pub.dev/packages/package_info_plus/versions/8.3.1) | `8.3.1` | fluttercommunity.dev | Android, iOS, macOS, Linux, Windows, web | Expose installed version/build in About. Reliable metadata; platform integration. | package_info_plus_platform_interface, ffi, etc. |
| [`path_provider`](https://pub.dev/packages/path_provider/versions/2.1.6) | `2.1.6` | flutter.dev | Android, iOS, macOS, Linux, Windows | Persistent documents path for file cache and profile image. Storage location abstraction; web unsupported for dart:io files. | platform-specific path_provider plugins |
| [`image_picker`](https://pub.dev/packages/image_picker/versions/1.2.4) | `1.2.4` | flutter.dev | Android, iOS, web, desktop with feature caveats | System photo picker and camera capture. OS picker; camera capture not universal on desktop. | image_picker_android, image_picker_ios, cross_file etc. |
| [`permission_handler`](https://pub.dev/packages/permission_handler/versions/12.0.3) | `12.0.3` | baseflow.com | Android, iOS, macOS, desktop depending on platform | Request camera and iOS photo permission. Handles denied/restricted states; needs manifest and Podfile setup. | permission_handler_platform_interface, Android/iOS implementations |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons/versions/1.0.9) | `1.0.9` | fluttercommunity.dev | All Flutter platforms | iOS-style icon font. Small and simple; many Material screens do not require it. | Flutter asset/font package |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints/versions/6.0.0) | `6.0.0` | flutter.dev | Development only | Analyzer lint configuration (dev-only). Catches style/quality defects; version must match Dart SDK. | lints |

## Platform checks

- Android: Flutter, Kotlin/Gradle and camera permission; gallery uses Android system picker without broad media permission.
- iOS: `ios/Runner/Info.plist` has photo/camera purpose strings; `ios/Podfile` contains the camera/photo permission macros.
- macOS: Flutter desktop supports core workflows; camera capture may be unavailable without additional delegate.
- Web: `dart:io` photo/cache implementations are mobile/desktop oriented; **web support is not a verified target** of this release.
- Pub locks the transitive dependency graph in `pubspec.lock`; run `flutter pub get` (do not delete lock during release), `flutter pub outdated`, and `flutter analyze`.

## Publication-date evidence

Use each version link above to record its **published timestamp** and screen capture if required by R33. Dates were not invented from relative displays (e.g., “15 months ago”). Package publisher attribution and supported platforms should also be rechecked against the pinned version, not a later major release.
