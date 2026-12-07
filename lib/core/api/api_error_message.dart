import 'api_exception.dart';

/// Exhaustive mapping: adding an ApiException subclass forces a new case.
String apiErrorMessage(ApiException exception) => switch (exception) {
  NoConnectionException() => 'Offline. Connect and try again.',
  UnauthorizedException() => 'Your session expired. Please sign in.',
  NotFoundException() => 'This item is gone. Go back and refresh.',
  ServerException(:final status) => 'Server error $status. Please retry.',
  BadResponseException() => 'Invalid data from the server.',
  RequestException(:final message) => message,
};

/// Use the same safe message for errors shown outside AsyncStateView.
String userFacingError(Object? error) => error is ApiException
    ? apiErrorMessage(error)
    : 'Something went wrong. Please retry.';
