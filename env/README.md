# Environment modes

- `prod.json`: **offline fake demonstration**, no external network needed. The app shows `production` in About.
- `real.example.json`: template only. Copy to `real.json` and replace host with your **actual** HTTPS MockAPI base URL. Never use the placeholder host for a real release.
- `USE_FAKES` is compile-time (`--dart-define-from-file`), not a runtime switch. Rebuild after changing mode.

On macOS (from project root):

```bash
flutter run --dart-define-from-file=env/prod.json
cp env/real.example.json env/real.json
# Edit env/real.json with your real MockAPI URL
flutter run --dart-define-from-file=env/real.json
```

MockAPI is a classroom/demo service, not an authenticated private database. Do not store secrets or private reading notes there.
