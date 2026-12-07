import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

import 'book_cache.dart';
import 'cached_catalogue.dart';

class FileBookCache implements BookCache {
  const FileBookCache();

  Future<File> _file() async {
    final documents = await getApplicationDocumentsDirectory();
    return File('${documents.path}/reading_tracker_catalogue_cache.json');
  }

  @override
  Future<CachedCatalogue?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final value =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return CachedCatalogue.fromJson(value);
    } on Exception catch (error) {
      if (kDebugMode) {
        developer.log('Invalid catalogue cache: $error', name: 'cache');
      }
      return null;
    } on TypeError catch (error) {
      if (kDebugMode) {
        developer.log('Invalid catalogue cache type: $error', name: 'cache');
      }
      return null;
    }
  }

  @override
  Future<void> write(CachedCatalogue snapshot) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(snapshot.toJson()), flush: true);
  }
}
