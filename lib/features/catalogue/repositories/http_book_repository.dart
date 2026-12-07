import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/cache/book_cache.dart';
import '../../../core/cache/cached_catalogue.dart';
import '../models/book.dart';
import 'book_repository.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository({required this.api, required this.cache});
  final ApiClient api;
  final BookCache cache;
  bool _stale = false;

  @override
  bool get lastResultStale => _stale;

  @override
  Future<List<Book>> searchBooks(String query) async {
    _stale = false;
    final normalized = query.trim();
    try {
      // Open Library performs the search; results are not filtered locally.
      final response = await api.getJson(
        '/search.json',
        query: {
          'q': normalized.isEmpty ? 'classic literature' : normalized,
          'fields': 'key,title,author_name,first_publish_year,cover_i,subject,language',
          'limit': '30',
        },
      );
      if (response is! Map<String, dynamic> || response['docs'] is! List) {
        throw const BadResponseException('catalogue.docs: expected a list');
      }
      final books = <Book>[];
      for (final entry in response['docs'] as List<dynamic>) {
        try {
          if (entry is! Map<String, dynamic>) {
            throw const FormatException('document must be an object');
          }
          final raw = Map<String, dynamic>.from(entry);
          final cover = raw['cover_i'];
          if (cover is num) {
            raw['coverUrl'] =
                'https://covers.openlibrary.org/b/id/${cover.toInt()}-M.jpg';
          }
          books.add(Book.fromJson(raw));
        } on Exception catch (error) {
          throw BadResponseException('catalogue.docs item: $error');
        } on TypeError catch (error) {
          throw BadResponseException('catalogue.docs item type: $error');
        }
      }
      try {
        await cache.write(
          CachedCatalogue(
            query: normalized,
            savedAt: DateTime.now(),
            books: books,
          ),
        );
      } on Exception catch (error) {
        // Failure to cache must never hide a successful network response.
        if (kDebugMode) {
          developer.log('Cannot write catalogue cache: $error', name: 'cache');
        }
      }
      return List.unmodifiable(books);
    } on NoConnectionException {
      final snapshot = await cache.read();
      if (snapshot != null &&
          (snapshot.query == normalized || normalized.isEmpty)) {
        _stale = true;
        return List.unmodifiable(snapshot.books);
      }
      rethrow;
    }
  }

  @override
  Future<Book?> getBookById(String id) async {
    if (!RegExp(r'^/works/OL[0-9]+W$').hasMatch(id)) {
      throw const RequestException('Invalid Open Library work ID');
    }
    try {
      final json = await api.getJson('$id.json');
      if (json is! Map<String, dynamic>) {
        throw const BadResponseException('book detail: expected object');
      }
      final value = Map<String, dynamic>.from(json);
      final covers = value['covers'];
      if (covers is List && covers.isNotEmpty && covers.first is num) {
        value['coverUrl'] =
            'https://covers.openlibrary.org/b/id/${(covers.first as num).toInt()}-M.jpg';
      }
      return Book.fromJson(value);
    } on NotFoundException {
      return null;
    } on FormatException catch (error) {
      throw BadResponseException('book detail: $error');
    } on TypeError catch (error) {
      throw BadResponseException('book detail type: $error');
    }
  }
}
