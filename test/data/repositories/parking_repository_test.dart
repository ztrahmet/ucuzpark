import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';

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
    visit: Visit(stay: Duration(hours: 1)),
    radius: SearchRadius.km1,
  );
  const closesAt6 = '08:00-18:00';
  final near = testCarPark(id: 1, location: const GeoPoint(41.001, 29));
  final nearer = testCarPark(id: 2);
  final far = testCarPark(id: 3, location: const GeoPoint(41.1, 29));

  setUp(() {
    api = MockIsparkApi();
    now = testTime;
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

  /// Everything that [stream] emits, and the error it ends with, if any.
  Future<({List<T> data, ApiException? error})> collect<T>(
    Stream<T> stream,
  ) async {
    final data = <T>[];
    try {
      await stream.forEach(data.add);
    } on ApiException catch (error) {
      return (data: data, error: error);
    }
    return (data: data, error: null);
  }

  List<(int, int?)> idsAndPricesOf(List<ParkingOption> options) {
    return [for (final option in options) (option.carPark.id, option.kurus)];
  }

  Future<List<(int, int?)>> idsAndPrices({bool refresh = false}) async {
    final found = await collect(
      repository.findParking(search, refresh: refresh),
    );
    return idsAndPricesOf(found.data.last);
  }

  void goOffline() {
    clearInteractions(api);
    when(api.fetchCarParks).thenThrow(const NoConnectionException());
    when(() => api.fetchCarParkDetail(any()))
        .thenThrow(const NoConnectionException());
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

    test('uses recent data after the app was closed', () async {
      await idsAndPrices();
      clearInteractions(api);
      repository = ParkingRepository(api, database, now: () => now);

      final found = await collect(repository.findParking(search));

      expect(found.data.map(idsAndPricesOf), [
        [(1, 9000), (2, 15000)],
      ]);
      verifyZeroInteractions(api);
    });

    test('shows saved data while it loads the latest', () async {
      await idsAndPrices();
      now = now.add(const Duration(hours: 1));
      when(api.fetchCarParks)
          .thenAnswer((_) async => [testCarPark(id: 2, listedFreeSpaces: 3)]);

      final found = await collect(repository.findParking(search));

      expect(found.data.map(idsAndPricesOf), [
        [(1, 9000), (2, 15000)],
        [(2, 15000)],
      ]);
      expect(found.data.last.single.freeSpaces?.count, 3);
      expect(found.error, isNull);
    });

    test('waits for the prices when some are not saved', () async {
      failDetail(1);
      await idsAndPrices();
      when(() => api.fetchCarParkDetail(1)).thenAnswer(
        (_) async => testCarParkDetail(carParkId: 1, tariff: 'Tam Gün : 90,00'),
      );

      final found = await collect(repository.findParking(search));

      expect(found.data.map(idsAndPricesOf), [
        [(1, 9000), (2, 15000)],
      ]);
    });

    test('loads free spaces but not prices again on refresh', () async {
      await idsAndPrices();
      now = now.add(const Duration(minutes: 1));
      when(api.fetchCarParks)
          .thenAnswer((_) async => [testCarPark(id: 2, listedFreeSpaces: 3)]);

      final found = await collect(
        repository.findParking(search, refresh: true),
      );

      expect(found.data.last.single.freeSpaces?.count, 3);
      expect(found.data.last.single.kurus, 15000);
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

    test('still shows a car park whose detail fails, and says so', () async {
      failDetail(1);

      final found = await collect(repository.findParking(search));

      expect(idsAndPricesOf(found.data.last), [(2, 15000), (1, null)]);
      expect(found.error, isA<NoConnectionException>());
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

      final found = await collect(repository.findParking(search));

      expect(found.data, isEmpty);
      expect(found.error, isA<NoConnectionException>());
    });

    test('stops asking for details once the connection is gone', () async {
      when(api.fetchCarParks).thenAnswer(
        (_) async => [for (var id = 1; id <= 20; id++) testCarPark(id: id)],
      );
      when(() => api.fetchCarParkDetail(any()))
          .thenAnswer((_) async => throw const NoConnectionException());

      final found = await collect(repository.findParking(search));

      expect(found.error, isA<NoConnectionException>());
      verify(() => api.fetchCarParkDetail(any())).called(4);
    });

    test('fails when the list cannot be loaded', () async {
      when(api.fetchCarParks).thenThrow(const ServerErrorException(503));

      final found = await collect(repository.findParking(search));

      expect(found.data, isEmpty);
      expect(found.error, isA<ServerErrorException>());
    });
  });

  group('ParkingRepository.findParking without a connection', () {
    test('shows the saved data with its time and the error', () async {
      await idsAndPrices();
      goOffline();
      now = now.add(const Duration(hours: 3));

      final found = await collect(repository.findParking(search));

      expect(found.error, isA<NoConnectionException>());
      expect(idsAndPricesOf(found.data.last), [(1, 9000), (2, 15000)]);
      expect(found.data.last.first.dataFrom, testTime);
      expect(found.data.last.first.areFreeSpacesOutdated, isTrue);
      // It does not even try to load details.
      verifyNever(() => api.fetchCarParkDetail(any()));
    });

    test('tells how old a price is that cannot be loaded again', () async {
      await idsAndPrices();
      now = now.add(const Duration(days: 2));
      failDetail(1);
      failDetail(2);

      final found = await collect(repository.findParking(search));

      expect(found.error, isA<NoConnectionException>());
      expect(idsAndPricesOf(found.data.last), [(1, 9000), (2, 15000)]);
      expect(found.data.last.first.dataFrom, testTime);
    });

    test('tells how old the list is when a price is newer', () async {
      await idsAndPrices();
      now = now.add(const Duration(days: 1));
      await collect(repository.findCarPark(1, search));
      goOffline();
      now = now.add(const Duration(days: 2));

      final found = await collect(repository.findCarPark(1, search));

      expect(found.data.single.dataFrom, testTime);
    });

    test('still knows that no car park is near', () async {
      when(api.fetchCarParks).thenAnswer((_) async => [far]);
      await idsAndPrices();
      goOffline();
      now = now.add(const Duration(hours: 1));

      final found = await collect(repository.findParking(search));

      expect(found.data.last, isEmpty);
    });

    test('says so when a refresh returns recent saved data', () async {
      await idsAndPrices();
      goOffline();
      now = now.add(const Duration(minutes: 1));

      final found = await collect(
        repository.findParking(search, refresh: true),
      );

      expect(found.error, isA<NoConnectionException>());
      expect(found.data.last, hasLength(2));
      expect(found.data.last.first.areFreeSpacesOutdated, isFalse);
    });

    test('shows what there is when only some prices are saved', () async {
      failDetail(1);
      await idsAndPrices();
      goOffline();
      now = now.add(const Duration(hours: 1));

      final found = await collect(repository.findParking(search));

      expect(found.error, isA<NoConnectionException>());
      expect(idsAndPricesOf(found.data.single), [(2, 15000), (1, null)]);
    });

    test('fails when nothing useful is saved for this place', () async {
      await idsAndPrices();
      goOffline();
      now = now.add(const Duration(hours: 1));

      final found = await collect(
        repository.findParking(
          ParkingSearch(
            destination: MapPoint(far.location),
            visit: search.visit,
            radius: search.radius,
          ),
        ),
      );

      expect(found.data, isEmpty);
      expect(found.error, isA<NoConnectionException>());
    });
  });

  group('ParkingRepository free spaces', () {
    setUp(() {
      when(api.fetchCarParks)
          .thenAnswer((_) async => [testCarPark(id: 2, listedFreeSpaces: 1)]);
    });

    void whenDetailSays(int? freeSpaces) {
      when(() => api.fetchCarParkDetail(2)).thenAnswer(
        (_) async => testCarParkDetail(carParkId: 2, freeSpaces: freeSpaces),
      );
    }

    Future<FreeSpaces?> freeSpaces({bool refresh = false}) async {
      final options = repository.findParking(search, refresh: refresh);
      return (await options.last).single.freeSpaces;
    }

    test('come from the detail when it was loaded last', () async {
      whenDetailSays(12);

      expect(await freeSpaces(), FreeSpaces(12, measuredAt: testTime));
    });

    test('come from the list when it was loaded last', () async {
      whenDetailSays(12);
      await freeSpaces();
      now = now.add(const Duration(minutes: 1));

      expect(await freeSpaces(refresh: true), FreeSpaces(1, measuredAt: now));
    });

    test('stay unknown when the car park was never measured', () async {
      whenDetailSays(null);

      expect(await freeSpaces(), isNull);
      now = now.add(const Duration(minutes: 1));
      expect(await freeSpaces(refresh: true), isNull);
    });
  });

  group('ParkingRepository.findCarPark', () {
    test('shows the saved data first and then the latest', () async {
      await idsAndPrices();
      now = now.add(const Duration(minutes: 1));
      when(() => api.fetchCarParkDetail(1)).thenAnswer(
        (_) async => testCarParkDetail(
          carParkId: 1,
          tariff: 'Tam Gün : 95,00',
          freeSpaces: 7,
        ),
      );

      final found = await collect(repository.findCarPark(1, search));

      expect(found.data.map((option) => option.kurus), [9000, 9500]);
      expect(found.data.last.freeSpaces?.count, 7);
      expect(found.error, isNull);
    });

    test('makes the next search show the same', () async {
      await idsAndPrices();
      now = now.add(const Duration(minutes: 1));
      when(() => api.fetchCarParkDetail(1)).thenAnswer(
        (_) async => testCarParkDetail(
          carParkId: 1,
          tariff: 'Tam Gün : 95,00',
          freeSpaces: 7,
        ),
      );
      final option = await repository.findCarPark(1, search).last;
      clearInteractions(api);

      expect((await repository.findParking(search).last).first, option);
      verifyZeroInteractions(api);
    });

    test('judges the saved data for the current time when offline', () async {
      when(api.fetchCarParks)
          .thenAnswer((_) async => [testCarPark(id: 1, workHours: closesAt6)]);
      await idsAndPrices();
      goOffline();
      // 17:30 in Istanbul.
      now = DateTime.utc(2026, 6, 15, 14, 30);

      final found = await collect(repository.findCarPark(1, search));

      expect(found.error, isA<NoConnectionException>());
      expect(found.data.single.openingStatus, OpeningStatus.closesDuringStay);
      expect(found.data.single.areFreeSpacesOutdated, isTrue);
    });

    test('keeps the saved data when the car park is not found', () async {
      await idsAndPrices();
      when(() => api.fetchCarParkDetail(1)).thenAnswer((_) async => null);

      final found = await collect(repository.findCarPark(1, search));

      expect(found.data.single.kurus, 9000);
      expect(found.error, isNull);
    });

    test('works without its database', () async {
      await database.breakDown();

      final option = await repository.findCarPark(1, search).last;

      expect(option.kurus, 9000);
    });

    test('fails when the list no longer has the car park', () async {
      final found = await collect(repository.findCarPark(99, search));

      expect(found.data, isEmpty);
      expect(found.error, isA<UnexpectedResponseException>());
    });
  });
}
