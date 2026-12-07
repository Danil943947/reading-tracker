# MockAPI setup — Reading Tracker

You do **not** need PostgreSQL installed on your Mac. The service hosts a
mock REST resource with real HTTP `GET`, `POST`, `PUT` and `DELETE` endpoints.

## Create the resource

1. Visit https://mockapi.io/ and sign in (you control the account).
2. Create a project with an HTTPS base URL such as
   `https://YOUR-ID.mockapi.io/api/v1`.
3. Add a resource named exactly **`reading_entries`**.
4. Add fields with the exact spelling and value types below:

| Field | Type | Example |
| --- | --- | --- |
| id | service-generated string | `1` |
| bookId | string | `/works/OL123W` |
| title | string | `Dune` |
| status | string | `reading` |
| pagesRead | number | `55` |
| totalPages | number | `300` |
| rating | number or nullable | `4` |
| notes | string or nullable | `Good book` |
| startDate | ISO-8601 date string or null | `2026-11-20T00:00:00.000` |
| finishDate | ISO-8601 date string or null | `null` |

**Important:** `rating`, `notes`, `startDate` and `finishDate` are optional
in the Dart model. If your selected MockAPI schema generates empty strings
for optional fields, configure the service to keep them null/omitted, or the
model will correctly report invalid data. `status` must be one of
`wantToRead`, `reading`, `completed`.

5. Leave the resource empty initially. The app's POST operation creates records.
6. Open `https://YOUR-ID.mockapi.io/api/v1/reading_entries` in a browser.
   A new resource should respond with an empty JSON array `[]`.
7. Run the app with:

```sh
flutter run --dart-define=USE_FAKES=false \
  --dart-define=CRUD_BASE_URL=https://YOUR-ID.mockapi.io/api/v1
```

## Expected HTTP calls

- `GET /reading_entries` → JSON array.
- `GET /reading_entries/{id}` → item or 404.
- `POST /reading_entries` → created item, HTTP 201.
- `PUT /reading_entries/{id}` → updated item, HTTP 200.
- `DELETE /reading_entries/{id}` → HTTP 200 or 204.

Open Library requests go to `https://openlibrary.org/search.json?q=...`.
Search is performed by Open Library, not by filtering the first page locally.

## Security and limitations

MockAPI is **not a private authenticated production database**. The demo
Bearer token is not a genuine user identity. Do not put private information or
real passwords in the collection or share its base URL publicly. This exercise
is to demonstrate HTTP, repositories, errors and CRUD using a hosted mock
backend, as allowed by F8/R8. A real production user service would require
separate authorization and per-user access rules.

**Exam/demo:** `--dart-define=USE_FAKES=true` is fully independent from
Open Library and MockAPI. The test demo account is
`reader@example.com / password123`.
