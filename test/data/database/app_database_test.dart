import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';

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
      await database.saveCarParks(
        (data: [testCarPark(id: 1), testCarPark(id: 2)], loadedAt: loadedAt),
      );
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
}
