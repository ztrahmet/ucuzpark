import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/http/retry_once_interceptor.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';

void main() {
  late FakeHttpAdapter server;

  IsparkApi apiWith(List<FakeAnswer> answers) {
    server = FakeHttpAdapter(answers);
    final dio = Dio()..httpClientAdapter = server;
    dio.interceptors.add(RetryOnceInterceptor(dio, delay: Duration.zero));
    return IsparkApi(dio);
  }

  final list = answer(readFixtureText('ispark/list'));

  group('IsparkApi', () {
    test('loads all car parks', () async {
      final api = apiWith([list]);

      expect(await api.fetchCarParks(), hasLength(229));
      expect(server.requests, [
        Uri.parse('https://api.ibb.gov.tr/ispark/Park'),
      ]);
    });

    test('loads the detail of one car park', () async {
      final api = apiWith([answer(readFixtureText('ispark/detail_3068'))]);

      final detail = await api.fetchCarParkDetail(3068);

      expect(detail?.detail.tariff, startsWith('0-1 Saat'));
      expect(server.requests, [
        Uri.parse('https://api.ibb.gov.tr/ispark/ParkDetay?id=3068'),
      ]);
    });

    test('returns null for an unknown car park', () async {
      final api = apiWith([
        answer(readFixtureText('ispark/detail_unknown_id')),
      ]);

      expect(await api.fetchCarParkDetail(99999999), isNull);
    });

    final temporaryProblems = <String, FakeAnswer>{
      'a server error': answer('', status: 503),
      'no connection': failWith(DioExceptionType.connectionError),
      'a slow connection': failWith(DioExceptionType.connectionTimeout),
      'a slow answer': failWith(DioExceptionType.receiveTimeout),
      'a dropped connection': failWith(
        DioExceptionType.unknown,
        error: const HttpException('Connection closed'),
      ),
    };
    for (final MapEntry(key: name, value: problem)
        in temporaryProblems.entries) {
      test('tries a second time after $name', () async {
        final api = apiWith([problem, list]);

        expect(await api.fetchCarParks(), hasLength(229));
        expect(server.requests, hasLength(2));
      });
    }

    test('gives up after the second failed connection', () async {
      final offline = failWith(DioExceptionType.connectionError);
      final api = apiWith([offline, offline, list]);

      await expectLater(
        api.fetchCarParks(),
        throwsA(isA<NoConnectionException>()),
      );
      expect(server.requests, hasLength(2));
    });

    test('reports the status of a server error', () async {
      final broken = answer('', status: 500);
      final api = apiWith([broken, broken]);

      await expectLater(
        api.fetchCarParks(),
        throwsA(
          isA<ServerErrorException>().having(
            (error) => error.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });

    test('does not repeat a request the server rejects', () async {
      final api = apiWith([answer('', status: 404), list]);

      await expectLater(
        api.fetchCarParks(),
        throwsA(isA<ServerErrorException>()),
      );
      expect(server.requests, hasLength(1));
    });

    final unreadableAnswers = <String, FakeAnswer>{
      'cut-off JSON': answer('[{"parkID":30'),
      'a web page': answer('<html>Bakım</html>', contentType: 'text/html'),
      'an empty body': answer(''),
    };
    for (final MapEntry(key: name, value: unreadable)
        in unreadableAnswers.entries) {
      test('reports $name as an unexpected response', () async {
        final api = apiWith([unreadable, list]);

        await expectLater(
          api.fetchCarParks(),
          throwsA(isA<UnexpectedResponseException>()),
        );
        expect(server.requests, hasLength(1));
      });
    }
  });
}
