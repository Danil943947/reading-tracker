# Junior Flutter interview

Practice question set (the official lecture list was not supplied; questions 10 and 14 follow the handout).

## 1. What is Flutter?

Flutter is a UI toolkit for building applications from one Dart codebase. In `lib/app.dart`, MaterialApp defines the root of Reading Tracker. Flutter builds the interface from a tree of widgets.

## 2. What is Dart?

Dart is the language used to write Flutter applications. In `lib/features/catalogue/models/book.dart`, Dart defines typed book objects. Null safety distinguishes a required String from an optional String?.

## 3. StatelessWidget vs StatefulWidget

A StatelessWidget describes UI without its own mutable State, while StatefulWidget has a separate State object. In `catalogue_screen.dart`, the screen uses State for its search controller and timer. A StatelessWidget can still rebuild when inherited dependencies change.

## 4. What is the widget lifecycle?

A State object has lifecycle methods for initialization, building and cleanup. In `catalogue_screen.dart`, the search controller and timer are managed by the screen state. Disposing resources prevents callbacks from acting on a removed screen.

## 5. What is a Future?

A Future represents one eventual value or error. In `http_book_repository.dart`, searchBooks returns a Future containing a list of books. Waiting for network I/O does not require blocking the UI thread.

## 6. What are async and await?

The async keyword declares an asynchronous function, and await suspends that function until its Future completes. In `api_client.dart`, _request awaits the HTTP response. Exceptions from an awaited Future can be handled with try and catch.

## 7. Future vs Stream

A Future completes once, while a Stream can emit multiple events. In `book_details_screen.dart`, a Future loads book details. A continuous event feed would instead be a candidate for a Stream.

## 8. What is FutureBuilder?

FutureBuilder builds UI from the snapshot of a Future. In `book_details_screen.dart`, it displays the result of the detail request. Keeping the Future in a State field avoids recreating it on every build.

## 9. What is ChangeNotifier?

ChangeNotifier is a class that notifies its registered listeners about state changes. In `book_provider.dart`, it manages the catalogue loading state and results. Calling notifyListeners lets subscribed widgets rebuild.

## 10. What is the difference between watch, read and select?

Watch subscribes to a provided object, read accesses it without subscribing, and select subscribes to a selected value. In `catalogue_screen.dart`, watch displays results and read triggers search, while `book_details_screen.dart` uses select for the saved-book flag. Select can avoid rebuilding a widget when unrelated provider properties change.

## 11. What is dependency injection?

Dependency injection means supplying a dependency from outside rather than creating it inside a class. In `book_provider.dart`, the repository is supplied through the constructor. This allows the same provider to work with fake and HTTP implementations.

## 12. What is a repository?

A repository provides an interface for accessing application data. In `book_repository.dart` and `http_book_repository.dart`, the catalogue contract is separated from HTTP implementation. The provider therefore does not need to know the details of HTTP requests.

## 13. What are REST and CRUD?

REST is an architectural style for resource-oriented network services, and CRUD means create, read, update and delete. In `http_reading_repository.dart`, reading records are managed using HTTP methods. POST creates records, GET reads them, PUT updates them and DELETE removes them.

## 14. How do you handle JSON int vs double?

JSON numbers may decode as int or double in Dart. In `book.dart`, the publication year is checked as num and converted using toInt. For a decimal field, checking num and calling toDouble is safer than assuming every incoming number is already a double.

## 15. What are fromJson and toJson?

These methods convert between Dart models and JSON-compatible maps. In `book.dart`, fromJson creates a Book and toJson returns its fields as a map. The HTTP layer separately uses JSON decoding or encoding for the actual text representation.

## 16. How do you handle HTTP errors?

HTTP status codes and network exceptions describe request outcomes. In `api_client.dart`, the client handles response codes and a ten-second timeout. Typed exceptions in `api_exception.dart` allow callers to distinguish connection failures from other errors.

## 17. What is caching?

Caching saves previously retrieved data for later use. In `file_book_cache.dart`, the last successful catalogue result is stored locally. When the connection fails, the HTTP book repository can return cached data and flag it as stale.

## 18. SharedPreferences vs secure storage

SharedPreferences stores ordinary settings, while secure storage is intended for sensitive values. In `preferences_settings_repository.dart`, preferences hold app settings and `secure_token_store.dart` holds the demo token. The fake authentication system is not a production security boundary.

## 19. What are unit and widget tests?

Unit tests verify isolated logic, while widget tests verify Flutter UI behavior. In `reading_entry_test.dart`, progress logic is tested and `server_retry_widget_test.dart` checks retry behavior. Fake dependencies make these tests independent of live network responses.

## 20. How does navigation work?

Navigation moves between screens or changes the active tab. In `main_shell.dart`, IndexedStack preserves the state of the main tabs and `app_routes.dart` defines named routes. Navigator can push a new route and pop it to return to the previous screen.

## Stories

### Bug story — reading status
The project changelog records a mismatch between saved reading status and page progress. One possible first guess was that the problem was only in the visible progress indicator; I would need to confirm my actual first guess before presenting it as fact. The fix normalized status against page counts, filled the pages when Completed was selected, and reset them for Want to Read. Regression tests cover the corrected behavior. My takeaway is to test the underlying model rules, not only the displayed label.

### Design decision — Provider and repositories
Shared library state is used on more than one screen. Keeping it in each screen with setState would make synchronization harder. Provider keeps this state in one place, while repository interfaces separate it from data access. The interface can then update after notifyListeners without implementing HTTP in each widget.

### What I would do differently
I would prioritize an explicit persistent cache for reading records and a clearer offline-write strategy. The current real-mode catalogue has a file cache, but the collection's connection-loss fallback only preserves records already in memory. For a future project I would design offline persistence and conflict handling before adding more screens.

## Rehearsal
Mark slow answers with a star after the timed practice. No timed results have been recorded here yet.
