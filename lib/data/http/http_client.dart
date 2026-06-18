import 'package:dio/dio.dart';
import 'package:ucuzpark/data/http/retry_once_interceptor.dart';

/// The HTTP client that all APIs of the app share.
Dio createHttpClient() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'User-Agent': 'UcuzPark'},
    ),
  );
  dio.interceptors.add(RetryOnceInterceptor(dio));
  return dio;
}
