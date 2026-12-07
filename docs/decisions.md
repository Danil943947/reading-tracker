# Design decisions — Reading Tracker (individual project)

1. Owner: Danil Kozlov. Group source by feature; reject a single oversized `lib/` module.
2. Owner: Danil Kozlov. Use `BookRepository` and `ReadingRepository`; reject direct HTTP from screens.
3. Owner: Danil Kozlov. Keep deterministic `Fake…Repository` classes; reject network-only exams.
4. Owner: Danil Kozlov. Use immutable models with JSON conversions; reject widget-held mutable records.
5. Owner: Danil Kozlov. Give each feature its own `ChangeNotifier`; reject one global state object.
6. Owner: Danil Kozlov. Store demo bearer tokens in secure storage; reject plain preferences for tokens.
7. Owner: Danil Kozlov. Keep fake reading records in preferences; reject losing demo progress on restart.
8. Owner: Danil Kozlov. Initialize settings before `runApp`; reject a theme flash on restart.
9. Owner: Danil Kozlov. Join a Book and a ReadingEntry in `ReadingBook`; reject joins in build methods.
10. Owner: Danil Kozlov. Validate total/read pages both in the model and form; reject UI-only business rules.
11. Owner: Danil Kozlov. Ignore obsolete catalogue requests by request ID; reject out-of-order search results.
12. Owner: Danil Kozlov. Use Open Library for remote search and details; reject downloading an entire catalogue.
13. Owner: Danil Kozlov. Use hosted HTTPS MockAPI for CRUD; reject running local PostgreSQL for this assignment.
14. Owner: Danil Kozlov. Cache the last successful catalogue query in app documents; reject silently fabricated offline results.
15. Owner: Danil Kozlov. Use a fake auth repository with a secure bearer token; reject a separate production identity service not required by F3.
