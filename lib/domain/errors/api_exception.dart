/// Why data could not be loaded from the internet.
sealed class const ApiException() implements Exception;

/// The server could not be reached, or did not answer in time.
final class const NoConnectionException() extends ApiException;

/// The server answered with an error status.
final class const ServerErrorException(final int? statusCode)
    extends ApiException;

/// The server answered, but not with the data we expect.
final class const UnexpectedResponseException() extends ApiException;
