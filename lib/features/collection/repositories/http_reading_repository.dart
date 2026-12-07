import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/reading_entry.dart';
import 'reading_repository.dart';

class HttpReadingRepository implements ReadingRepository {
  HttpReadingRepository({required this.api, this.path = '/reading_entries'});
  final ApiClient api;
  final String path;

  ReadingEntry _entry(dynamic value) {
    try {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('expected an object');
      }
      return ReadingEntry.fromJson(value);
    } on Exception catch (error) {
      throw BadResponseException('reading_entries: invalid field ($error)');
    } on TypeError catch (error) {
      throw BadResponseException('reading_entries: invalid field ($error)');
    }
  }

  @override
  Future<List<ReadingEntry>> getAll() async {
    final response = await api.getJson(path, authenticated: true);
    if (response is! List) {
      throw const BadResponseException('reading_entries: expected a list');
    }
    return List<ReadingEntry>.unmodifiable(response.map(_entry));
  }

  @override
  Future<ReadingEntry?> getById(String id) async {
    try {
      return _entry(
        await api.getJson(
          '$path/${Uri.encodeComponent(id)}',
          authenticated: true,
        ),
      );
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<ReadingEntry> create(ReadingEntry draft) async {
    if (draft.validationError case final String problem) {
      throw RequestException(problem);
    }
    final current = await getAll();
    if (current.any((item) => item.bookId == draft.bookId)) {
      throw const RequestException('This book is already in your library.');
    }
    final payload = Map<String, dynamic>.from(draft.toJson())..remove('id');
    final response = await api.postJson(path, payload);
    return _entry(response);
  }

  @override
  Future<ReadingEntry> update(ReadingEntry entry) async {
    if (entry.validationError case final String problem) {
      throw RequestException(problem);
    }
    final response = await api.putJson(
      '$path/${Uri.encodeComponent(entry.id)}',
      entry.toJson(),
    );
    return _entry(response);
  }

  @override
  Future<void> delete(String id) async {
    await api.deleteJson('$path/${Uri.encodeComponent(id)}');
  }
}
