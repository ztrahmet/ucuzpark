import 'dart:io';

import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/data/photon/place_parser.dart';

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

  group('AppDatabase car parks', () {
    test('starts without a list', () async {
      expect(await database.loadCarParks(), isNull);
    });

    test('returns the real list exactly as it was saved', () async {
      final carParks = parseCarParks(readFixture('ispark/list'));
      await database.saveCarParks((data: carParks, loadedAt: loadedAt));

      final saved = await database.loadCarParks();

      expect(saved?.data, unorderedEquals(carParks));
      expect(saved?.loadedAt, loadedAt);
    });

    test('replaces the earlier list', () async {
      await database.saveCarParks((
        data: [testCarPark(id: 1), testCarPark(id: 2)],
        loadedAt: loadedAt,
      ));
      final newer = testCarPark(id: 2, listedFreeSpaces: 3);
      await database.saveCarParks((data: [newer], loadedAt: later));

      final saved = await database.loadCarParks();

      expect(saved?.data, [newer]);
      expect(saved?.loadedAt, later);
    });
  });

  group('AppDatabase details', () {
    test('returns the details that were saved', () async {
      final measured = testCarParkDetail(carParkId: 1);
      final unknown = testCarParkDetail(carParkId: 2, freeSpaces: null);
      await database.saveDetail((data: measured, loadedAt: loadedAt));
      await database.saveDetail((data: unknown, loadedAt: later));

      expect(await database.loadDetails([1, 2, 3]), {
        1: (data: measured, loadedAt: loadedAt),
        2: (data: unknown, loadedAt: later),
      });
    });

    test('replaces an earlier detail', () async {
      final newer = testCarParkDetail(tariff: 'Tam Gün : 99,00', freeSpaces: 0);
      await database.saveDetail((
        data: testCarParkDetail(),
        loadedAt: loadedAt,
      ));
      await database.saveDetail((data: newer, loadedAt: later));

      expect(await database.loadDetails([7]), {
        7: (data: newer, loadedAt: later),
      });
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
    await database.saveCarParks((data: [testCarPark()], loadedAt: loadedAt));
    await database.savePlaces('moda', (data: const [], loadedAt: loadedAt));
    await database.customStatement("UPDATE car_park_rows SET type = 'boat'");
    await database.customStatement(
      "UPDATE place_search_rows SET places = '{}'",
    );

    expect(await database.loadCarParks(), isNull);
    expect(await database.loadPlaces('moda'), isNull);
  });

  test('never shows a list that is only half saved', () async {
    final carParks = [for (var id = 1; id <= 300; id++) testCarPark(id: id)];
    await database.saveCarParks((data: carParks, loadedAt: loadedAt));

    final saving = database.saveCarParks((data: carParks, loadedAt: later));
    final lists = await Future.wait([
      for (var i = 0; i < 10; i++) database.loadCarParks(),
    ]);
    await saving;

    expect(lists.map((list) => list?.data.length), everyElement(300));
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
    expect(await updated.loadCarParks(), isNull);

    final carParks = [testCarPark()];
    await updated.saveCarParks((data: carParks, loadedAt: loadedAt));
    await updated.savePlaces('taksim', (data: const [], loadedAt: loadedAt));
    expect((await updated.loadCarParks())?.data, carParks);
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
