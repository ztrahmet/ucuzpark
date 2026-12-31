import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

import '../../helpers/broken_database.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockIsparkApi api;
  late AppDatabase database;
  late DateTime now;
  late ParkingRepository repository;

  const search = ParkingSearch(
    destination: Place(name: 'Moda', area: '', location: GeoPoint(41, 29)),
    stay: Duration(hours: 1),
    radius: SearchRadius.km1,
  );
  final near = testCarPark(id: 1, location: const GeoPoint(41.001, 29));
  final nearer = testCarPark(id: 2);
  final far = testCarPark(id: 3, location: const GeoPoint(41.1, 29));

  setUp(() {
    api = MockIsparkApi();
    now = DateTime.utc(2026, 7, 1, 9);
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    repository = ParkingRepository(api, database, now: () => now);

    when(api.fetchCarParks).thenAnswer((_) async => [near, nearer, far]);
    when(() => api.fetchCarParkDetail(1)).thenAnswer(
      (_) async => testCarParkDetail(carParkId: 1, tariff: 'Tam Gün : 90,00'),
    );
    when(() => api.fetchCarParkDetail(2)).thenAnswer(
      (_) async => testCarParkDetail(carParkId: 2, tariff: 'Tam Gün : 150,00'),
    );
  });

  void failDetail(int id) {
    when(() => api.fetchCarParkDetail(id))
        .thenThrow(const NoConnectionException());
  }

  Future<List<(int, int?)>> idsAndPrices({bool refresh = false}) async {
    final results = await repository.findParking(search, refresh: refresh);
    return [
      for (final option in results.options) (option.carPark.id, option.kurus),
    ];
  }

  group('ParkingRepository.findParking', () {
    test('ranks the car parks within the radius', () async {
      expect(await idsAndPrices(), [(1, 9000), (2, 15000)]);
      verifyNever(() => api.fetchCarParkDetail(3));
    });

    test('is empty when no car park is near', () async {
      when(api.fetchCarParks).thenAnswer((_) async => [far]);

      expect(await idsAndPrices(), isEmpty);
    });

    test('loads the list again after 5 minutes', () async {
      await idsAndPrices();
      now = now.add(const Duration(minutes: 4, seconds: 59));
      await idsAndPrices();
      verify(api.fetchCarParks).called(1);

      now = now.add(const Duration(seconds: 1));
      await idsAndPrices();
      verify(api.fetchCarParks).called(1);
    });

    test('loads the list again when the clock was set back', () async {
      await idsAndPrices();
      now = now.subtract(const Duration(days: 1));
      await idsAndPrices();

      verify(api.fetchCarParks).called(2);
    });

    test('loads prices again after 24 hours', () async {
      await idsAndPrices();
      now = now.add(const Duration(hours: 23, minutes: 59));
      await idsAndPrices();
      verify(() => api.fetchCarParkDetail(1)).called(1);

      now = now.add(const Duration(minutes: 1));
      await idsAndPrices();
      verify(() => api.fetchCarParkDetail(1)).called(1);
    });

    test('uses saved data after the app was closed', () async {
      await idsAndPrices();
      clearInteractions(api);
      repository = ParkingRepository(api, database, now: () => now);

      expect(await idsAndPrices(), [(1, 9000), (2, 15000)]);
      verifyZeroInteractions(api);
    });

    test('keeps an old price when loading a new one fails', () async {
      await idsAndPrices();
      now = now.add(const Duration(days: 2));
      failDetail(1);
      failDetail(2);

      expect(await idsAndPrices(), [(1, 9000), (2, 15000)]);
    });

    test('loads free spaces but not prices again on refresh', () async {
      await idsAndPrices();
      when(api.fetchCarParks)
          .thenAnswer((_) async => [testCarPark(id: 2, listedFreeSpaces: 3)]);

      final results = await repository.findParking(search, refresh: true);

      expect(results.options.single.freeSpaces, 3);
      expect(results.options.single.kurus, 15000);
      verify(() => api.fetchCarParkDetail(2)).called(1);
    });

    test('loads at most 4 details at a time', () async {
      var running = 0;
      var mostRunning = 0;
      when(api.fetchCarParks).thenAnswer(
        (_) async => [for (var id = 1; id <= 10; id++) testCarPark(id: id)],
      );
      when(() => api.fetchCarParkDetail(any())).thenAnswer((call) async {
        mostRunning = max(mostRunning, ++running);
        await pumpEventQueue();
        running--;
        return testCarParkDetail(carParkId: call.positionalArguments[0] as int);
      });

      expect(await idsAndPrices(), hasLength(10));
      expect(mostRunning, 4);
    });

    test('still shows a car park whose detail fails', () async {
      failDetail(1);

      expect(await idsAndPrices(), [(2, 15000), (1, null)]);
    });

    test('tries a failed detail again next time', () async {
      failDetail(1);
      await idsAndPrices();
      when(() => api.fetchCarParkDetail(1)).thenAnswer(
        (_) async => testCarParkDetail(carParkId: 1, tariff: 'Tam Gün : 90,00'),
      );

      expect(await idsAndPrices(), [(1, 9000), (2, 15000)]);
    });

    test('still shows a car park the detail service does not know', () async {
      when(() => api.fetchCarParkDetail(1)).thenAnswer((_) async => null);

      expect(await idsAndPrices(), [(2, 15000), (1, null)]);
    });

    test('works without its database', () async {
      await database.breakDown();

      expect(await idsAndPrices(), [(1, 9000), (2, 15000)]);
    });

    test('fails when no detail can be loaded', () async {
      failDetail(1);
      failDetail(2);

      await expectLater(
        repository.findParking(search),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('stops asking for details once the connection is gone', () async {
      when(api.fetchCarParks).thenAnswer(
        (_) async => [for (var id = 1; id <= 20; id++) testCarPark(id: id)],
      );
      when(() => api.fetchCarParkDetail(any()))
          .thenAnswer((_) async => throw const NoConnectionException());

      await expectLater(
        repository.findParking(search),
        throwsA(isA<NoConnectionException>()),
      );
      verify(() => api.fetchCarParkDetail(any())).called(4);
    });

    test('fails when the list cannot be loaded', () async {
      when(api.fetchCarParks).thenThrow(const ServerErrorException(503));

      await expectLater(
        repository.findParking(search),
        throwsA(isA<ServerErrorException>()),
      );
    });
  });

  group('ParkingRepository.findParking without a connection', () {
    final firstLoad = DateTime.utc(2026, 7, 1, 9);

    void goOffline() {
      clearInteractions(api);
      when(api.fetchCarParks).thenThrow(const NoConnectionException());
      when(() => api.fetchCarParkDetail(any()))
          .thenThrow(const NoConnectionException());
    }

    test('returns the last saved results with their time', () async {
      final online = await repository.findParking(search);
      expect(online.error, isNull);
      expect(online.loadedAt, firstLoad);

      goOffline();
      now = now.add(const Duration(days: 3));
      final offline = await repository.findParking(search);

      expect(offline.error, isA<NoConnectionException>());
      expect(offline.loadedAt, firstLoad);
      expect(offline.options.map((option) => option.carPark.id), [1, 2]);
      expect(offline.options.first.kurus, 9000);
      expect(offline.options.first.areFreeSpacesOutdated, isTrue);
      // It does not even try to load details.
      verifyNever(() => api.fetchCarParkDetail(any()));
    });

    test('says so when a refresh returns recent saved results', () async {
      await repository.findParking(search);
      goOffline();
      now = now.add(const Duration(minutes: 1));

      final results = await repository.findParking(search, refresh: true);

      expect(results.error, isA<NoConnectionException>());
      expect(results.options, hasLength(2));
      expect(results.options.first.areFreeSpacesOutdated, isFalse);
    });

    test('fails when nothing useful is saved for this place', () async {
      await repository.findParking(search);
      goOffline();
      now = now.add(const Duration(hours: 1));

      await expectLater(
        repository.findParking(
          ParkingSearch(
            destination: MapPoint(far.location),
            stay: search.stay,
            radius: search.radius,
          ),
        ),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('also uses saved results when the server has a problem', () async {
      await repository.findParking(search);
      when(api.fetchCarParks).thenThrow(const ServerErrorException(500));

      final results = await repository.findParking(search, refresh: true);

      expect(results.error, isA<ServerErrorException>());
      expect(results.options, hasLength(2));
    });
  });

  group('ParkingRepository.refreshOption', () {
    test('loads the latest price and free spaces', () async {
      final option = (await repository.findParking(search)).options.first;
      when(() => api.fetchCarParkDetail(1)).thenAnswer(
        (_) async => testCarParkDetail(
          carParkId: 1,
          tariff: 'Tam Gün : 95,00',
          freeSpaces: 1,
        ),
      );

      final refreshed = await repository.refreshOption(option, search);

      expect(refreshed.kurus, 9500);
      expect(refreshed.freeSpaces, 1);
      expect(refreshed.meters, option.meters);
      // The next search uses the new price without loading it again.
      expect(await idsAndPrices(), [(1, 9500), (2, 15000)]);
      verify(() => api.fetchCarParkDetail(1)).called(2);
    });

    test('knows when free spaces are unknown', () async {
      final option = (await repository.findParking(search)).options.first;
      when(() => api.fetchCarParkDetail(1)).thenAnswer(
        (_) async => testCarParkDetail(carParkId: 1, freeSpaces: null),
      );

      final refreshed = await repository.refreshOption(option, search);

      expect(option.freeSpaces, 40);
      expect(refreshed.freeSpaces, isNull);
    });

    test('keeps the option when the car park is not found', () async {
      final option = (await repository.findParking(search)).options.first;
      when(() => api.fetchCarParkDetail(1)).thenAnswer((_) async => null);

      expect(await repository.refreshOption(option, search), option);
    });
  });
}
