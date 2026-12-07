import 'cached_catalogue.dart';

abstract interface class BookCache {
  Future<CachedCatalogue?> read();
  Future<void> write(CachedCatalogue snapshot);
}
