import 'package:dio/dio.dart';

/// Sends a failed request a second time if the problem may be temporary.
class RetryOnceInterceptor(
  final Dio _dio, {
  final Duration delay = const Duration(seconds: 1),
}) extends Interceptor {
  static const _retriedKey = 'retried';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (request.extra.containsKey(_retriedKey) || !_maybeTemporary(err)) {
      return handler.next(err);
    }

    request.extra[_retriedKey] = true;
    await Future<void>.delayed(delay);
    try {
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (secondError) {
      handler.next(secondError);
    }
  }

  bool _maybeTemporary(DioException error) => switch (error.type) {
    .badResponse => (error.response?.statusCode ?? 0) >= 500,
    .cancel || .badCertificate => false,
    .unknown => error.error is! FormatException,
    _ => true,
  };
}
