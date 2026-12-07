# TEAM — Reading Tracker (individual development)

**Developer:** Danil Kozlov  
**Student ID:** 24B070185  
**Role:** sole developer (architecture, Flutter UI, repositories, models, state, tests, documentation, Android release)  
**Instructor arrangement:** one-person development explicitly permitted.

| Scope / feature | Owner |
| --- | --- |
| `lib/features/catalogue/` | Danil Kozlov |
| `lib/features/collection/` | Danil Kozlov |
| `lib/features/auth/` | Danil Kozlov |
| `lib/features/profile/` | Danil Kozlov |
| `lib/core/api/`, `lib/core/cache/`, `lib/core/storage/` | Danil Kozlov |
| `test/`, `docs/`, `android/`, releases | Danil Kozlov |

Pair-only requirement for a second reviewer and a second 35%-contribution share does not apply with instructor approval. Do not create fabricated review commits or co-authors. Maintain genuine commits and inspect `git shortlog -sn` before submission.

**Public catalogue:** https://openlibrary.org  
**CRUD service:** hosted MockAPI.io, resource path `/reading_entries`. Concrete HTTPS project base URL **not yet provided**; set through `CRUD_BASE_URL` and document it here once created/confirmed. Avoid publishing personal records in MockAPI: it is a demo backend, not secured per-user storage.

**Actual GitHub repository/release URLs:** not yet verified in this archive, to be added only after publishing.
