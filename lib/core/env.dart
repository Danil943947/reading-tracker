class Env {
  const Env._();

  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: true,
  );
  static const String name = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );
  static const String host = 'openlibrary.org';
  // Copy the project URL from MockAPI, e.g. https://abc.mockapi.io/api/v1
  static const String crudBaseUrl = String.fromEnvironment(
    'CRUD_BASE_URL',
    defaultValue: '',
  );
  static const String collectionResource = '/reading_entries';

  static Uri get crudBaseUri {
    final uri = Uri.tryParse(crudBaseUrl.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        uri.fragment.isNotEmpty) {
      throw StateError(
        'Real mode requires --dart-define=CRUD_BASE_URL=https://YOUR_HOST.mockapi.io/api/v1',
      );
    }
    return uri;
  }
}
