import 'dart:developer';

// R6: the sealed hierarchy. Screens switch on it exhaustively.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No answer at all: SocketException or a timeout.
class NoConnectionException extends ApiException {
  const NoConnectionException();
}

/// Their server: 5xx.
class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

/// 404: the thing does not exist.
class NotFoundException extends ApiException {
  const NotFoundException();
}

/// 401: the token is missing or wrong.
class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

/// Any other 4xx: my request was wrong.
class RequestException extends ApiException {
  const RequestException(this.status);
  final int status;
}

/// JSON we could not read: a bug report, not a Retry.
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;

  @override
  String toString() => 'BadResponseException: ${detail ?? ''}';
}

/// F10: a BadResponseException is a bug report, not a Retry — so the
/// resource and the field go to the log once, where it is caught.
/// Every model calls this in its `on ApiException catch`.
void logIfBug(ApiException e) {
  if (e is BadResponseException) log(e.toString(), name: 'api');
}
