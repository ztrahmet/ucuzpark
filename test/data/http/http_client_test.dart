import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/http/http_client.dart';
import 'package:ucuzpark/data/http/retry_once_interceptor.dart';

void main() {
  test('the shared client has timeouts, a retry and its own User-Agent', () {
    final client = createHttpClient();

    expect(client.options.connectTimeout, const Duration(seconds: 10));
    expect(client.options.receiveTimeout, const Duration(seconds: 10));
    expect(client.options.headers['User-Agent'], 'UcuzPark');
    expect(
      client.interceptors.whereType<RetryOnceInterceptor>(),
      hasLength(1),
    );
  });
}
