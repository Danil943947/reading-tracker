# v1.0.0 code changes (against Week 2)

- Refactored oversized build methods in login and reading entry detail screens.
- Fixed shelf join: lookup exact work ID, preserve saved entries through catalogue errors, resolve four at a time and remember selected metadata.
- Routed UI exceptions through `apiErrorMessage` mapping; added book-detail error Retry.
- Fixed Android gallery picker permission logic to use system picker; only camera is requested at runtime on Android.
- Created own Android application ID, custom icons, adaptive icon and splash.
- Added Gradle signing configuration reading **only** a local ignored `android/key.properties`.
- Prepared v1.0.0 version, environment configurations, regression tests and technical release documentation.

Flutter analyzer, test and signed APK status: pending verification on developer Mac. Some tasks (real MockAPI base URL, Postman evidence, real device and video) cannot be completed from the source archive alone.
