# Failure trace and handling — reproducible example

**Scope:** this document explains the actual code paths. It is not a fabricated device stack trace or a claim of a previously observed crash.

## Reproduction fixture

Provide `GET /reading_entries` with HTTP 200 and a JSON list whose `pagesRead` field is a **string**, e.g. `"pagesRead":"fifty"`, when the model requires a number. A wrong-type model test exercises the same conversion rule.

## Trace through source

1. `lib/core/api/api_client.dart` — `ApiClient.getJson()` decodes valid JSON into a list, without deciding the schema.
2. `lib/features/collection/repositories/http_reading_repository.dart` — `getAll()` maps through `_entry()` and calls `ReadingEntry.fromJson()`.
3. `lib/features/collection/models/reading_entry.dart` — `(json['pagesRead'] as num).toInt()` throws when it is a string.
4. `HttpReadingRepository._entry()` catches the `TypeError` and throws `BadResponseException('reading_entries: invalid field (...)')`.
5. `lib/features/collection/providers/reading_provider.dart` — `load()` catches the exception and sets `LoadStatus.error`.
6. `lib/core/widgets/async_state_view.dart` — the library displays the safe `Invalid data from the server.` message and a Retry button.

## Root cause and prevention

The backend sent a field with an unexpected JSON type. The repository owns the conversion to `BadResponseException`, rather than exposing a raw type error to the UI. `test/collection/http_reading_repository_test.dart` covers malformed payloads. For a teacher demonstration, reproduce with a mock HTTP response and copy the **actual** test output or device log here before submitting; do not invent a stack trace.
