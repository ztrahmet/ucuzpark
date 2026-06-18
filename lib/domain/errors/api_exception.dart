/// Why data could not be loaded from the internet.
sealed class ApiException implements Exception {
  const ApiException();
}

/// The server could not be reached, or did not answer in time.
final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

/// The server answered with an error status.
final class ServerErrorException extends ApiException {
  const ServerErrorException(this.statusCode);

  final int? statusCode;
}

/// The server answered, but not with the data we expect.
final class UnexpectedResponseException extends ApiException {
  const UnexpectedResponseException();
}
