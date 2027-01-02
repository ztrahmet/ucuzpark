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
      expect(
        '${server.requests.single.uri}',
        'https://api.ibb.gov.tr/ispark/Park',
      );
    });

    test('loads the detail of one car park', () async {
      final api = apiWith([answer(readFixtureText('ispark/detail_3068'))]);

      final detail = await api.fetchCarParkDetail(3068);

      expect(detail?.detail.tariff, startsWith('0-1 Saat'));
      expect(
        '${server.requests.single.uri}',
        'https://api.ibb.gov.tr/ispark/ParkDetay?id=3068',
      );
    });

    test('asks the Park and Ride service for its own car parks', () async {
      final api = apiWith([
        answer(readFixtureText('ispark/park_and_ride')),
        answer(readFixtureText('ispark/park_and_ride_1512')),
      ]);

      final bostanci = (await api.fetchParkAndRide()).last.carPark;
      final detail = await api.fetchCarParkDetail(bostanci.id);

      expect(bostanci.name, startsWith('Bostancı'));
      expect(detail?.detail.tariff, startsWith('0-1 Saat : 140,00;'));
      expect(server.requests.map((request) => request.uri.pathSegments.last), [
        'get_all_park_location_avp_parket_devamet',
        'get_areas_detail_avp_parket_devamet',
      ]);
      // It refuses GET.
      expect(server.requests.map((request) => request.method).toSet(), {
        'POST',
      });
      expect(server.requests.last.data, {'park_id': 1512});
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
    test('tries a second time if the problem may be temporary', () async {
      for (final MapEntry(key: name, value: problem)
          in temporaryProblems.entries) {
        final api = apiWith([problem, list]);
        expect(await api.fetchCarParks(), hasLength(229), reason: name);
        expect(server.requests, hasLength(2), reason: name);
      }
    });

    test('gives up after the second time, and says why', () async {
      for (final (problem, error) in [
        (
          failWith(DioExceptionType.connectionError),
          isA<NoConnectionException>(),
        ),
        (answer('', status: 500), isA<ServerErrorException>()),
      ]) {
        final api = apiWith([problem, problem, list]);
        await expectLater(api.fetchCarParks(), throwsA(error));
        expect(server.requests, hasLength(2));
      }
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
    test('reports an answer that it cannot read', () async {
      for (final MapEntry(key: name, value: unreadable)
          in unreadableAnswers.entries) {
        final api = apiWith([unreadable, list]);
        await expectLater(
          api.fetchCarParks(),
          throwsA(isA<UnexpectedResponseException>()),
          reason: name,
        );
        expect(server.requests, hasLength(1), reason: name);
      }
    });
  });
}
