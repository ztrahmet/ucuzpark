import 'dart:io';

import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/data/photon/place_parser.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fixtures.dart';

void main() {
  late AppDatabase database;

  final loadedAt = DateTime.utc(2026, 8, 1, 9, 30);
  final later = DateTime.utc(2026, 8, 1, 10);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
  });

  CityParking cityWith(List<KnownCarPark> carParks, {DateTime? listedAt}) {
    return CityParking({
      for (final known in carParks) known.carPark.id: known,
    }, listedAt: listedAt ?? loadedAt);
  }

  group('AppDatabase car parks', () {
    final listed = KnownCarPark(
      carPark: testCarPark(id: 1),
      listedAt: loadedAt,
    );
    final complete = listed.withDetail((data: testDetail(), loadedAt: later));

    test('starts without any', () async {
      expect(await database.loadCity(), isNull);
    });

    test('returns the real list exactly as it was saved', () async {
      final city = const CityParking.unknown().withList((
        data: parseCarParks(readFixture('ispark/list')),
        loadedAt: loadedAt,
      ));
      await database.saveCity(city);

      expect(await database.loadCity(), city);
    });

    test('returns all details, also when nothing is measured', () async {
      final notMeasured = KnownCarPark(
        carPark: testCarPark(id: 2),
        listedAt: loadedAt,
      ).withDetail((data: testDetail(freeSpaces: null), loadedAt: later));
      final city = cityWith([complete, notMeasured]);
      await database.saveCity(city);

      expect(await database.loadCity(), city);
    });

    test('replaces the earlier list', () async {
      final other = KnownCarPark(
        carPark: testCarPark(id: 2),
        listedAt: loadedAt,
      );
      await database.saveCity(cityWith([listed, other]));
      final newer = KnownCarPark(carPark: testCarPark(id: 2), listedAt: later);
      final city = cityWith([newer], listedAt: later);
      await database.saveCity(city);

      expect(await database.loadCity(), city);
    });

    test('updates a single car park', () async {
      await database.saveCity(cityWith([listed]));
      await database.saveCarPark(complete);

      expect(await database.loadCity(), cityWith([complete]));
    });
  });

  group('AppDatabase places', () {
    test('returns the places that were saved for a text', () async {
      final places = parsePlaces(readFixture('photon/taksim'));
      await database.savePlaces('taksim', (data: places, loadedAt: loadedAt));

      final saved = await database.loadPlaces('taksim');

      expect(saved?.data, places);
      expect(saved?.loadedAt, loadedAt);
      expect(await database.loadPlaces('moda'), isNull);
    });

    test('keeps the 100 latest searches', () async {
      for (var i = 0; i < 101; i++) {
        await database.savePlaces('search $i', (
          data: const [],
          loadedAt: loadedAt.add(Duration(minutes: i)),
        ));
      }

      expect(await database.loadPlaces('search 0'), isNull);
      expect(await database.loadPlaces('search 1'), isNotNull);
      expect(await database.loadPlaces('search 100'), isNotNull);
    });
  });

  test('ignores saved values that cannot be read', () async {
    await database.saveCity(
      cityWith([KnownCarPark(carPark: testCarPark(), listedAt: loadedAt)]),
    );
    await database.savePlaces('moda', (data: const [], loadedAt: loadedAt));
    await database.customStatement("UPDATE car_parks SET type = 'boat'");
    await database.customStatement(
      "UPDATE place_search_rows SET places = '{}'",
    );

    expect(await database.loadCity(), isNull);
    expect(await database.loadPlaces('moda'), isNull);
  });

  test('never shows a list that is only half saved', () async {
    final city = cityWith([
      for (var id = 1; id <= 300; id++)
        KnownCarPark(
          carPark: testCarPark(id: id),
          listedAt: loadedAt,
        ),
    ]);
    await database.saveCity(city);

    final saving = database.saveCity(city);
    final cities = await Future.wait([
      for (var i = 0; i < 10; i++) database.loadCity(),
    ]);
    await saving;

    expect(cities.map((city) => city?.carParks.length), everyElement(300));
  });

  test('an update replaces tables from earlier versions', () async {
    final file = await _emptyFile();
    final old = NativeDatabase(file);
    await old.ensureOpen(_Version1());
    await old.runCustom(
      'CREATE TABLE car_park_rows (id INTEGER PRIMARY KEY, district TEXT)',
    );
    await old.runCustom("INSERT INTO car_park_rows VALUES (7, 'KADIKÖY')");
    await old.runCustom(
      'CREATE TABLE detail_rows (car_park_id INTEGER PRIMARY KEY)',
    );
    await old.close();

    final updated = AppDatabase(NativeDatabase(file));
    addTearDown(updated.close);
    expect(await updated.loadCity(), isNull);
    final tables = await updated
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((row) => row.read<String>('name'))
        .get();
    expect(tables, unorderedEquals(['car_parks', 'place_search_rows']));

    final city = cityWith([
      KnownCarPark(carPark: testCarPark(), listedAt: loadedAt),
    ]);
    await updated.saveCity(city);
    await updated.savePlaces('taksim', (data: const [], loadedAt: loadedAt));
    expect(await updated.loadCity(), city);
    expect(await updated.loadPlaces('taksim'), isNotNull);
  });
}

class _Version1 extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

Future<File> _emptyFile() async {
  final folder = await Directory.systemTemp.createTemp('ucuzpark_test');
  addTearDown(() => folder.delete(recursive: true));
  return File('${folder.path}/database.sqlite');
}
