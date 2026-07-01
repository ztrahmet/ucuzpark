import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';

void main() {
  late FakeHttpAdapter server;

  PlaceRepository repositoryWith(List<FakeAnswer> answers) {
    server = FakeHttpAdapter(answers);
    return PlaceRepository(PhotonApi(Dio()..httpClientAdapter = server));
  }

  final taksim = answer(readFixtureText('photon/taksim'));

  group('PlaceRepository', () {
    test('asks Photon for places in Istanbul', () async {
      final repository = repositoryWith([taksim]);

      expect(await repository.search(' Taksim '), hasLength(5));

      final request = server.requests.single;
      expect(request.host, 'photon.komoot.io');
      expect(request.queryParameters, {
        'q': 'Taksim',
        'bbox': '27.95,40.80,29.95,41.60',
        'limit': '15',
      });
    });

    test('asks only once for the same text', () async {
      final repository = repositoryWith([taksim]);

      final first = await repository.search('Taksim');
      final second = await repository.search('taksim ');

      expect(second, first);
      expect(server.requests, hasLength(1));
    });

    test('asks again after an error', () async {
      final repository = repositoryWith([
        failWith(DioExceptionType.connectionError),
        taksim,
      ]);

      await expectLater(
        repository.search('Taksim'),
        throwsA(isA<NoConnectionException>()),
      );
      expect(await repository.search('Taksim'), isNotEmpty);
    });
  });
}
