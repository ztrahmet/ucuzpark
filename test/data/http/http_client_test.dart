import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/http/http_client.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  // A widget test, as its clock can be moved.
  testWidgets('requests end after 10 seconds, and are sent once more', (
    tester,
  ) async {
    final server = FakeHttpAdapter([
      failWith(DioExceptionType.connectionTimeout),
      answer('[]'),
    ]);
    final client = createHttpClient()..httpClientAdapter = server;
    Object? received;
    client
        .get<Object?>('https://example.org')
        .then((response) => received = response.data)
        .ignore();

    await tester.pump(const Duration(seconds: 1));
    expect(received, isEmpty);
    for (final request in server.requests) {
      expect(request.connectTimeout, const Duration(seconds: 10));
      expect(request.receiveTimeout, const Duration(seconds: 10));
      expect(request.headers['User-Agent'], 'UcuzPark');
    }
    expect(server.requests, hasLength(2));
  });
}
