# Changelog

## [1.0.0+1] — Release candidate source, 2026-11-23

- Prepared the first stable source milestone from the existing Week 2 codebase (not a rewrite).
- Corrected the reading-library join to resolve saved book IDs directly, preserve the shelf on catalogue outages and cache resolved metadata per session.
- Refactored long UI builds and normalized user-visible `ApiException` messages, including book detail Retry.
- Reduced broad Android photo permissions in favor of the Android system picker.
- Set a unique Android application ID, app label, custom book launcher icon, adaptive icon and Android 12 splash resources.
- Added a local-keystore-only Gradle signing configuration; no debug signing fallback.
- Added production fake-mode env, example real-backend env, Android release instructions, trace, 14-point evidence checklist and regression tests.

**Status:** Not signed / not yet published. Create the v1.0.0 GitHub Release only after real local Flutter checks and a signed APK exist.

## [0.8.0+2] — Week 2 source milestone (not a GitHub Release)

- Added Open Library HTTP book search/detail; hosted MockAPI CRUD; bearer/401 handling.
- Added file cache, stale banner, profile photo flow and HTTP/widget tests.

## [0.7.0+1] — Days 1–7 source prototype (not a GitHub Release)

- Added fake offline catalogue and persisted collection, demo auth, responsive screens and basic tests.

The later **v1.1.0+2** final release requires meaningful additional improvements, a separate signed APK, symbols and its own real changelog entry; do not publish two fake historical releases.
