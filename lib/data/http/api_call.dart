import 'package:dio/dio.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';

/// Runs [call] and turns its errors into an [ApiException], so that the rest
/// of the app does not depend on dio.
Future<T> runApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (error) {
    throw switch (error) {
      DioException(type: DioExceptionType.badResponse) => ServerErrorException(
        error.response?.statusCode,
      ),
      DioException(error: FormatException()) =>
        const UnexpectedResponseException(),
      _ => const NoConnectionException(),
    };
  } on FormatException {
    throw const UnexpectedResponseException();
  }
}
