# Reading Tracker

Reading Tracker helps students discover books and track their reading progress, status, ratings and notes. **Sole developer: Danil Kozlov (24B070185)**; the instructor approved individual work.

## Current version

**Source prepared for v1.0.0+1.** The project is **not yet a verified, signed or published GitHub Release**. Final Flutter checks, APK signing, Android device test and screenshots must be performed on the developer's Mac/device. No CI, device logs or APK are claimed to exist in this ZIP.

## Run in VS Code on macOS

```bash
flutter doctor -v
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run --dart-define-from-file=env/prod.json
```

Offline fake login: `reader@example.com` / `password123`. Fake repositories can be used with Wi-Fi disabled. To run against Open Library + actual hosted MockAPI, create `env/real.json` following [`env/README.md`](env/README.md) and [`docs/mockapi_setup.md`](docs/mockapi_setup.md):

```bash
flutter run --dart-define-from-file=env/real.json
```

## Screens and data

Login → Discover → Book details → Add/Edit reading entry → My Library → Entry details → Statistics → Settings → About (**9 reachable screens**). Catalogue uses server-side search with debounce. The reading collection supports CRUD, status filtering, progress sorting, confirmation before deletion, form validation and join with public book metadata. Dark mode, settings and profile photo persist after restart. Both list screens have loading/error/empty/data states and adapt at 600 px.

Open Library: `https://openlibrary.org` (`/search.json`, `/works/{id}.json`). Collection: MockAPI `/reading_entries` on the student's own HTTPS project; the exact host is supplied through environment config, never invented. Demo authentication is fake and its token is in secure storage; it is not production user authorization.

Offline: fake mode has no API requests and stores shelf entries in preferences. In real mode the latest successful catalogue search is cached to an app-documents JSON file with a stale banner; the collection shows an explicit offline error rather than pretending writes succeeded.

## Architecture (5 lines)

1. `lib/core/api` encapsulates HTTP, 10-second timeout, bearer, sealed exceptions and debug-only logging.
2. `lib/core/cache` stores the last successful catalogue query in app documents.
3. `lib/features/catalogue` owns immutable `Book`/`Author`, searching and details.
4. `lib/features/collection` owns `ReadingEntry`, full CRUD, and the `ReadingBook` join.
5. `lib/features/auth` / `lib/features/profile` own secure login token and saved settings/photo.

`lib/main.dart` selects Fake/Http repositories; screens depend on ChangeNotifier, not network code.

## Testing and quality

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
bash tool/check_layers.sh
```

The archive includes unit/widget tests for models, repositories, provider states, HTTP failures, the auth gate and Retry. **Actual final test count, time, analyzer output and format result: pending macOS verification.** Do not tick these boxes until run. A prior Week 2 run reportedly had 57 passing tests; that is not proof of the modified v1.0.0 tree.

## Android release

See [`docs/release_steps_mac.md`](docs/release_steps_mac.md) for key generation, signed ARM64 APK, obfuscation, per-version symbol backups and two backends. The release build deliberately does not use the debug keystore.

## Screenshots and demo recording (to capture from the running app)

- `docs/screenshots/catalogue.png` — catalogue and search
- `docs/screenshots/library.png` — personal collection
- `docs/screenshots/entry_form.png` — editing progress
- `docs/screenshots/settings.png` — profile/theme
- `docs/screenshot_about_release.png` — actual installed APK/version
- `docs/demo.mp4` or public recording link — 2-minute main flow

These paths describe required deliverables; **none is claimed to exist until captured**.

## Individual developer and decisions

| Scope | Owner |
| --- | --- |
| Catalogue, collection, auth, profile | Danil Kozlov |
| Core API/storage/cache, tests | Danil Kozlov |
| Documentation, Android release | Danil Kozlov |

Individual development approved by instructor; peer review and pair-commit percentages do not apply. See [`TEAM.md`](TEAM.md) and [`docs/decisions.md`](docs/decisions.md).

## Release checklist — 14 evidence-based boxes

Use this checklist only as evidence is actually collected. The full instructions are in [`docs/release_checklist.md`](docs/release_checklist.md).

- [ ] 01 `flutter pub get` succeeded
- [ ] 02 Dart formatting is clean
- [ ] 03 `flutter analyze` reports zero issues
- [ ] 04 `flutter test` passes offline in under 15 seconds
- [ ] 05 Layer script passes without violations
- [ ] 06 Fake mode works offline after app restart
- [ ] 07 Open Library real search and details work
- [ ] 08 MockAPI real CRUD and error cases work
- [ ] 09 Offline catalogue cache and stale banner verified
- [ ] 10 Android ID, name, icon and splash appear correctly
- [ ] 11 Local signing key created and used (not committed)
- [ ] 12 Signed arm64 APK created with obfuscation and saved symbols
- [ ] 13 Physical Android/mobile-data test and About screenshot captured
- [ ] 14 Real GitHub Release + CHANGELOG + screenshots and video published

Final course submission additionally requires **two actually published GitHub Releases** with arm64 APKs and screenshot/recording evidence. The final version is intended to be v1.1.0 or later.

## Other documents

- [`PROPOSAL.md`](PROPOSAL.md) — product scope
- [`docs/packages.md`](docs/packages.md) — dependency assessment
- [`docs/trace.md`](docs/trace.md) — reproducible failure path and handling
- [`docs/mockapi_setup.md`](docs/mockapi_setup.md) — create the CRUD backend
- [`CHANGELOG.md`](CHANGELOG.md) — source milestones and release notes
