import 'package:reading_tracker/core/cache/book_cache.dart';
import 'package:reading_tracker/core/cache/cached_catalogue.dart';

class MemoryBookCache implements BookCache {
  CachedCatalogue? saved;

  @override
  Future<CachedCatalogue?> read() async => saved;

  @override
  Future<void> write(CachedCatalogue snapshot) async {
    saved = snapshot;
  }
}
