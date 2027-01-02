import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

import '../../helpers/broken_database.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';

void main() {
  late FakeHttpAdapter server;
  late AppDatabase database;
  late Connection connection;
  late DateTime now;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    now = DateTime.utc(2026, 8, 11);
    connection = Connection(const Stream.empty());
  });

  PlaceRepository repositoryWith(List<FakeAnswer> answers) {
    server = FakeHttpAdapter(answers);
    return PlaceRepository(
      PhotonApi(Dio()..httpClientAdapter = server),
      database,
      connection,
      now: () => now,
    );
  }

  final taksim = answer(readFixtureText('photon/taksim'));

  group('PlaceRepository', () {
    test('asks Photon for places in Istanbul', () async {
      final repository = repositoryWith([taksim]);

      expect(await repository.search('Taksim'), hasLength(5));

      final request = server.requests.single.uri;
      expect(request.host, 'photon.komoot.io');
      expect(request.queryParameters, {
        'q': 'Taksim',
        'bbox': '27.95,40.8,29.95,41.6',
        'limit': '15',
      });
    });

    test('says when there is no connection', () async {
      final offline = repositoryWith([
        failWith(DioExceptionType.connectionError),
      ]);

      await expectLater(
        offline.search('Taksim'),
        throwsA(isA<NoConnectionException>()),
      );
      expect(connection.isOnline.value, isFalse);
    });

    test('remembers chosen places until they are forgotten', () async {
      const moda = Place(name: 'Moda', area: '', location: GeoPoint(41, 29));
      const taksim = Place(
        name: 'Taksim',
        area: '',
        location: GeoPoint(41, 28),
      );
      final repository = repositoryWith([]);

      await repository.remember(moda);
      now = now.add(const Duration(minutes: 1));
      await repository.remember(taksim);
      expect(await repository.watchRecent().first, [taksim, moda]);

      await repository.forget(taksim);
      expect(await repository.watchRecent().first, [moda]);
    });

    test('shows no error when the database is broken', () async {
      await database.breakDown();
      final repository = repositoryWith([]);
      const moda = Place(name: 'Moda', area: '', location: GeoPoint(41, 29));

      await repository.remember(moda);
      final watching = repository.watchRecent().listen(
        (_) => fail('Nothing is known'),
      );
      addTearDown(watching.cancel);
      await pumpEventQueue();
    });
  });
}
