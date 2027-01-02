import 'dart:async';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/park_and_ride_parser.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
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
  late Connection connection;

  const search = ParkingSearch(
    destination: Place(name: 'Moda', area: '', location: GeoPoint(41, 29)),
    visit: Visit(stay: Duration(hours: 1)),
    radiusInMeters: 1000,
  );
  final near = testCarPark(id: 1, location: const GeoPoint(41.001, 29));
  final nearer = testCarPark(id: 2);
  final far = testCarPark(id: 3, location: const GeoPoint(41.1, 29));

  /// Starts the app again. Only the database is still there.
  void restartApp() {
    connection = Connection(const Stream.empty());
    repository = ParkingRepository(api, database, connection, now: () => now);
  }

  void whenListHas(List<CarPark> carParks, {int freeSpaces = 40}) {
    final list = <ListedCarPark>[
      for (final carPark in carParks)
        (carPark: carPark, freeSpaces: freeSpaces),
    ];
    when(api.fetchCarParks).thenAnswer((_) async => list);
  }

  void whenDetailIs(int id, String tariff, {int? freeSpaces = 40}) {
    final answer = testDetail(tariff: tariff, freeSpaces: freeSpaces);
    when(() => api.fetchCarParkDetail(id)).thenAnswer((_) async => answer);
  }

  void failDetail(int id) {
    when(() => api.fetchCarParkDetail(id))
        .thenThrow(const NoConnectionException());
  }

  void goOffline() {
    clearInteractions(api);
    when(api.fetchCarParks).thenThrow(const NoConnectionException());
    when(() => api.fetchCarParkDetail(any()))
        .thenThrow(const NoConnectionException());
  }

  setUp(() {
    api = MockIsparkApi();
    now = testTime;
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    restartApp();

    when(api.fetchParkAndRide).thenAnswer((_) async => []);
    whenListHas([near, nearer, far]);
    whenDetailIs(1, 'Tam Gün : 90,00');
    whenDetailIs(2, 'Tam Gün : 150,00');
  });

  Future<List<ParkingOption>> known([ParkingSearch? other]) {
    return repository.watchParking(other ?? search).first;
  }

  /// Loads the car parks and returns what is known then.
  Future<List<ParkingOption>> load({bool refresh = false}) async {
    await repository.loadParking(search, refresh: refresh);
    return await known();
  }

  List<(int, int?)> pricesOf(List<ParkingOption> options) {
    return [for (final option in options) (option.carPark.id, option.kurus)];
  }

  Matcher fails<T extends ApiException>() => throwsA(isA<T>());

  group('ParkingRepository.loadParking', () {
    test('finds and ranks the car parks within the radius', () async {
      expect(pricesOf(await load()), [(1, 9000), (2, 15000)]);
      verifyNever(() => api.fetchCarParkDetail(3));
    });

    test('finds the nearest with its price when none is near', () async {
      whenListHas([far]);
      whenDetailIs(3, 'Tam Gün : 70,00');

      expect(pricesOf(await load()), [(3, 7000)]);
    });

    test('looks farther away until it finds a good match', () async {
      whenListHas([
        testCarPark(id: 1, workHours: '08:00-11:00'),
        testCarPark(id: 2, location: const GeoPoint(41.02, 29)),
        testCarPark(id: 3, location: const GeoPoint(41.03, 29)),
        testCarPark(id: 4, location: const GeoPoint(41.04, 29)),
      ]);
      whenDetailIs(2, 'Tam Gün Otobüs : 70,00');
      whenDetailIs(3, 'Tam Gün : 80,00');

      expect(pricesOf(await load()), [(3, 8000), (1, 9000)]);
      verifyNever(() => api.fetchCarParkDetail(4));
    });

    test('adds what only the Park and Ride service knows', () async {
      final both = testCarPark(id: ParkAndRideId.toApp(1));
      final only = testCarPark(id: ParkAndRideId.toApp(2));
      whenListHas([
        CarPark(
          id: 2,
          name: both.name,
          location: both.location,
          type: both.type,
          capacity: both.capacity,
          workHours: both.workHours,
        ),
      ]);
      whenDetailIs(only.id, 'Tam Gün : 80,00');
      when(api.fetchParkAndRide).thenAnswer(
        (_) async => [
          (carPark: both, freeSpaces: 9),
          (carPark: only, freeSpaces: 9),
        ],
      );

      expect(pricesOf(await load()), [(only.id, 8000), (2, 15000)]);

      when(api.fetchParkAndRide).thenThrow(const ServerErrorException(500));
      expect(await load(refresh: true), hasLength(2));
    });

    // A widget test, as its clock can be moved.
    testWidgets('waits only 4 seconds for the Park and Ride service', (
      tester,
    ) async {
      when(api.fetchParkAndRide)
          .thenAnswer((_) => Completer<List<ListedCarPark>>().future);
      var isLoaded = false;
      repository.loadCity().then((_) => isLoaded = true).ignore();
      await tester.pump(const Duration(seconds: 3));
      expect(isLoaded, isFalse);

      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(pumpEventQueue);
      await tester.pump();
      expect(isLoaded, isTrue);
    });

    test('loads the list again after 5 minutes', () async {
      await load();
      now = now.add(const Duration(minutes: 4, seconds: 59));
      await load();
      verify(api.fetchCarParks).called(1);

      now = now.add(const Duration(seconds: 1));
      await load();
      verify(api.fetchCarParks).called(1);

      // The clock was set back.
      now = now.subtract(const Duration(days: 1));
      await load();
      verify(api.fetchCarParks).called(1);
    });

    test('loads free spaces but not prices again on refresh', () async {
      await load();
      now = now.add(const Duration(minutes: 1));
      whenListHas([nearer], freeSpaces: 3);

      final options = await load(refresh: true);

      expect(options.single.freeSpaces, FreeSpaces(3, measuredAt: now));
      expect(options.single.kurus, 15000);
      verify(() => api.fetchCarParkDetail(2)).called(1);
    });

    test('loads at most 4 details at a time', () async {
      var running = 0;
      var mostRunning = 0;
      whenListHas([for (var id = 1; id <= 10; id++) testCarPark(id: id)]);
      when(() => api.fetchCarParkDetail(any())).thenAnswer((_) async {
        mostRunning = max(mostRunning, ++running);
        await pumpEventQueue();
        running--;
        return testDetail();
      });

      // Two searches together, like after two quick changes of the radius.
      await Future.wait([
        repository.loadParking(search),
        repository.loadParking(
          const ParkingSearch(
            destination: MapPoint(GeoPoint(41, 29)),
            visit: Visit(stay: Duration(hours: 1)),
            radiusInMeters: 2000,
          ),
        ),
      ]);
      expect(await known(), hasLength(10));
      expect(mostRunning, 4);
      verify(() => api.fetchCarParkDetail(any())).called(10);
    });

    test('shares the requests of pages that load at the same time', () async {
      await Future.wait([
        repository.loadParking(search),
        repository.loadParking(search, refresh: true),
        repository.loadCarPark(1),
      ]);

      verify(api.fetchCarParks).called(1);
      verify(() => api.fetchCarParkDetail(1)).called(1);
      verify(() => api.fetchCarParkDetail(2)).called(1);
    });

    test('knows whether the service can be reached', () async {
      when(api.fetchParkAndRide).thenThrow(const NoConnectionException());
      await load();
      expect(connection.isOnline.value, isTrue);

      goOffline();
      await expectLater(load(refresh: true), fails<NoConnectionException>());
      expect(connection.isOnline.value, isFalse);
    });

    test('can load again after an error', () async {
      goOffline();
      await expectLater(load(), fails<NoConnectionException>());

      whenListHas([nearer]);
      whenDetailIs(2, 'Tam Gün : 150,00');
      expect(pricesOf(await load()), [(2, 15000)]);
    });

    test('loads the others when one detail fails, and says so', () async {
      failDetail(1);

      await expectLater(load(), fails<NoConnectionException>());
      expect(pricesOf(await known()), [(2, 15000), (1, null)]);
    });

    test('still shows a car park the detail service does not know', () async {
      when(() => api.fetchCarParkDetail(1)).thenAnswer((_) async => null);

      expect(pricesOf(await load()), [(2, 15000), (1, null)]);
    });

    test('stops asking for details once the connection is gone', () async {
      whenListHas([for (var id = 1; id <= 20; id++) testCarPark(id: id)]);
      when(() => api.fetchCarParkDetail(any()))
          .thenAnswer((_) async => throw const NoConnectionException());

      await expectLater(load(), fails<NoConnectionException>());
      verify(() => api.fetchCarParkDetail(any())).called(4);
    });

    test('works without its database', () async {
      await database.breakDown();

      expect(pricesOf(await load()), [(1, 9000), (2, 15000)]);
    });
  });

  group('ParkingRepository.watchParking', () {
    test('shows nothing before the list is known', () async {
      final shown = <List<ParkingOption>>[];
      final watching = repository.watchParking(search).listen(shown.add);
      addTearDown(watching.cancel);
      await pumpEventQueue();
      expect(shown, isEmpty);

      await repository.loadCity();
      expect(shown.single, hasLength(2));
    });

    test('shows new data before the loading ends', () async {
      final prices = <List<(int, int?)>>[];
      final watching = repository
          .watchParking(search)
          .listen((options) => prices.add(pricesOf(options)));
      addTearDown(watching.cancel);

      var pricesAtTheEnd = <(int, int?)>[];
      await repository
          .loadParking(search)
          .then((_) => pricesAtTheEnd = prices.last);

      expect(prices.first, [(2, null), (1, null)]);
      expect(pricesAtTheEnd, [(1, 9000), (2, 15000)]);
    });

    test('shows what another page loaded', () async {
      await load();
      final prices = <int?>[];
      final watching = repository
          .watchParking(search)
          .listen((options) => prices.add(options.first.kurus));
      addTearDown(watching.cancel);
      await pumpEventQueue();

      whenDetailIs(1, 'Tam Gün : 95,00');
      await repository.loadCarPark(1);

      expect(prices, [9000, 9500]);
    });

    test('stops after it was cancelled', () async {
      var shown = 0;
      await load();
      final watching = repository.watchParking(search).listen((_) => shown++);
      await pumpEventQueue();
      await watching.cancel();
      await load(refresh: true);

      expect(shown, 1);
    });

    test('remembers everything after the app was closed', () async {
      final before = await load();
      clearInteractions(api);
      restartApp();

      expect(await load(), before);
      verifyZeroInteractions(api);
    });
  });

  group('ParkingRepository without a connection', () {
    Future<List<ParkingOption>> loadOffline([ParkingSearch? other]) async {
      goOffline();
      await expectLater(
        repository.loadParking(other ?? search, refresh: true),
        fails<NoConnectionException>(),
      );
      return await known(other);
    }

    test('still knows the data and how old it is', () async {
      await load();
      now = now.add(const Duration(hours: 3));
      restartApp();

      final options = await loadOffline();

      expect(pricesOf(options), [(1, 9000), (2, 15000)]);
      expect(options.first.dataFrom, testTime);
      expect(options.first.areFreeSpacesOutdated, isTrue);
      // It does not even try to load details.
      verifyNever(() => api.fetchCarParkDetail(any()));
    });

    test('keeps the prices of yesterday if there are no new ones', () async {
      await load();
      now = now.add(const Duration(days: 1));
      failDetail(1);
      whenDetailIs(2, 'Tam Gün : 80,00');
      await expectLater(load(), fails<NoConnectionException>());

      final options = await known();
      expect(pricesOf(options), [(2, 8000), (1, 9000)]);
      expect(options.last.dataFrom, testTime);
    });

    test('knows no price where nobody searched before', () async {
      await load();
      final elsewhere = ParkingSearch(
        destination: MapPoint(far.location),
        visit: search.visit,
        radiusInMeters: search.radiusInMeters,
      );

      expect(pricesOf(await loadOffline(elsewhere)), [(3, null)]);
    });
  });

  test('ParkingRepository.watchCity judges all car parks', () async {
    final shown = repository.watchCity(search.visit);
    await repository.loadCity();

    final options = await shown.first;
    expect(options.map((option) => option.carPark.id), [1, 2, 3]);
    expect(options.first.meters, isNull);
    verifyNever(() => api.fetchCarParkDetail(any()));
  });

  group('ParkingRepository.loadCarPark', () {
    Future<ParkingOption> knownCarPark(int id) {
      return repository.watchCarPark(id, search.visit).first;
    }

    test('loads the latest even if it is recent', () async {
      await load();
      whenDetailIs(1, 'Tam Gün : 95,00', freeSpaces: 7);
      await repository.loadCarPark(1);

      final option = await knownCarPark(1);
      expect(option.kurus, 9500);
      expect(option.freeSpaces?.count, 7);
      verify(api.fetchCarParks).called(1);
    });

    test('loads the list first when nothing is known', () async {
      await repository.loadCarPark(1);

      expect((await knownCarPark(1)).kurus, 9000);
    });

    test('judges the known data for the current time when offline', () async {
      whenListHas([testCarPark(id: 1, workHours: '08:00-18:00')]);
      await load();
      goOffline();
      // 17:30 in Istanbul.
      now = DateTime.utc(2026, 6, 15, 14, 30);

      await expectLater(
        repository.loadCarPark(1),
        fails<NoConnectionException>(),
      );
      final option = await knownCarPark(1);
      expect(option.openingStatus, OpeningStatus.closesDuringStay);
      expect(option.areFreeSpacesOutdated, isTrue);
    });

    test('keeps the known data when the service does not know it', () async {
      await load();
      when(() => api.fetchCarParkDetail(1)).thenAnswer((_) async => null);
      await repository.loadCarPark(1);

      expect((await knownCarPark(1)).kurus, 9000);
    });

    test('fails when the list does not have the car park', () async {
      await expectLater(
        repository.loadCarPark(99),
        fails<UnexpectedResponseException>(),
      );
    });
  });
}
