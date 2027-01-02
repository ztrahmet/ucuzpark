import 'dart:io';

import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/settings.dart';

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
    final complete = listed.withDetail((
      data: testDetail(
        freeMinutes: 15,
        monthlyLira: 3500,
        outline: const [GeoPoint(41, 29), GeoPoint(41.1, 29.1)],
      ),
      loadedAt: later,
    ));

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

    test('is as new as its latest list', () async {
      // Of a service that did not answer the last time.
      final kept = KnownCarPark(
        carPark: testCarPark(id: 2),
        listedAt: loadedAt,
      );
      final newer = KnownCarPark(carPark: testCarPark(id: 1), listedAt: later);
      final city = cityWith([newer, kept], listedAt: later);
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

  group('AppDatabase recent destinations', () {
    Place place(int number) => Place(
      name: 'Place $number',
      area: 'Kadıköy',
      location: const GeoPoint(41, 29),
    );

    DateTime at(int minute) => loadedAt.add(Duration(minutes: minute));

    Future<List<Place>> recent() => database.watchRecentDestinations().first;

    test('are returned with the latest first', () async {
      expect(await recent(), isEmpty);
      await database.saveRecentDestination(place(1), usedAt: at(1));
      await database.saveRecentDestination(place(2), usedAt: at(2));
      expect(await recent(), [place(2), place(1)]);

      await database.saveRecentDestination(place(1), usedAt: at(3));
      expect(await recent(), [place(1), place(2)]);
    });

    test('are the 10 latest', () async {
      for (var i = 1; i <= 12; i++) {
        await database.saveRecentDestination(place(i), usedAt: at(i));
      }

      expect(await recent(), [for (var i = 12; i > 2; i--) place(i)]);
    });

    test('can be deleted', () async {
      for (var i = 1; i <= 3; i++) {
        await database.saveRecentDestination(place(i), usedAt: at(i));
      }

      await database.deleteRecentDestination(place(2));
      expect(await recent(), [place(3), place(1)]);
    });

    test('are shown again after every change', () async {
      final shown = <int>[];
      final watching = database.watchRecentDestinations().listen(
        (places) => shown.add(places.length),
      );
      addTearDown(watching.cancel);
      await pumpEventQueue();

      await database.saveRecentDestination(place(1), usedAt: at(1));
      await pumpEventQueue();
      await database.deleteRecentDestination(place(1));
      await pumpEventQueue();

      expect(shown, [0, 1, 0]);
    });
  });

  test('AppDatabase keeps the settings', () async {
    expect(await database.loadSettings(), isNull);

    for (final settings in const [
      Settings(),
      Settings(
        usualStay: Duration(minutes: 30),
        usesParkAndRide: true,
        theme: ThemeChoice.dark,
        mapTheme: MapThemeChoice.light,
        language: 'tr',
      ),
    ]) {
      await database.saveSettings(settings);
      expect(await database.loadSettings(), settings);
    }
  });

  test('ignores saved values that cannot be read', () async {
    await database.saveCity(
      cityWith([KnownCarPark(carPark: testCarPark(), listedAt: loadedAt)]),
    );
    await database.customStatement("UPDATE car_parks SET type = 'boat'");

    expect(await database.loadCity(), isNull);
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

  test('an update keeps what belongs to the user', () async {
    final file = await _emptyFile();
    final old = NativeDatabase(file);
    await old.ensureOpen(_Version(5));
    await old.runCustom('CREATE TABLE car_parks (id INTEGER PRIMARY KEY)');
    await old.runCustom(
      'CREATE TABLE recent_destinations (name TEXT, area TEXT, latitude REAL, '
      'longitude REAL, used_at TEXT, '
      'PRIMARY KEY (name, latitude, longitude))',
    );
    await old.runCustom(
      'INSERT INTO recent_destinations '
      "VALUES ('Moda', 'Kadıköy', 41, 29, '2026-08-01T09:30:00.000Z')",
    );
    await old.close();

    // The update, and the next start.
    for (var i = 0; i < 2; i++) {
      final updated = _open(file);
      final places = await updated.watchRecentDestinations().first;
      expect(places.single.name, 'Moda');
      expect(await updated.loadSettings(), isNull);
      expect(await updated.loadCity(), isNull);
      await updated.close();
    }
  });

  test('an update keeps settings without a theme for the map', () async {
    final file = await _emptyFile();
    final old = NativeDatabase(file);
    await old.ensureOpen(_Version(6));
    await old.runCustom(
      'CREATE TABLE settings (id INTEGER PRIMARY KEY DEFAULT 0, '
      'usual_stay_in_minutes INTEGER NOT NULL, '
      'uses_park_and_ride INTEGER NOT NULL, theme TEXT NOT NULL, '
      'language TEXT)',
    );
    await old.runCustom("INSERT INTO settings VALUES (0, 60, 1, 'dark', 'tr')");
    await old.close();

    // The update, and the next start.
    for (var i = 0; i < 2; i++) {
      final updated = _open(file);
      expect(
        await updated.loadSettings(),
        const Settings(
          usualStay: Duration(hours: 1),
          usesParkAndRide: true,
          theme: ThemeChoice.dark,
          language: 'tr',
        ),
      );
      await updated.close();
    }
  });

  test('an update replaces tables from earlier versions', () async {
    final file = await _emptyFile();
    final old = NativeDatabase(file);
    await old.ensureOpen(_Version(1));
    await old.runCustom(
      'CREATE TABLE car_park_rows (id INTEGER PRIMARY KEY, district TEXT)',
    );
    await old.runCustom("INSERT INTO car_park_rows VALUES (7, 'KADIKÖY')");
    await old.runCustom(
      'CREATE TABLE detail_rows (car_park_id INTEGER PRIMARY KEY)',
    );
    await old.runCustom('CREATE TABLE place_search_rows (places TEXT)');
    await old.close();

    final updated = _open(file);
    addTearDown(updated.close);
    expect(await updated.loadCity(), isNull);
    final tables = await updated
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .map((row) => row.read<String>('name'))
        .get();
    expect(
      tables,
      unorderedEquals(['car_parks', 'recent_destinations', 'settings']),
    );

    final city = cityWith([
      KnownCarPark(carPark: testCarPark(), listedAt: loadedAt),
    ]);
    await updated.saveCity(city);
    expect(await updated.loadCity(), city);
  });

  group('a damaged file', () {
    late File file;

    setUp(() async => file = await _emptyFile());

    /// Starts the app, and closes it after [use].
    Future<T> withFile<T>(Future<T> Function(AppDatabase database) use) async {
      final database = _open(file);
      try {
        return await use(database);
      } finally {
        await database.close();
      }
    }

    const mine = Settings(theme: ThemeChoice.dark);
    const moda = Place(name: 'Moda', area: '', location: GeoPoint(41, 29));

    Future<void> saveAll() => withFile((database) async {
      await database.saveSettings(mine);
      await database.saveRecentDestination(moda, usedAt: loadedAt);
      await database.saveCity(
        cityWith([
          for (var id = 1; id < 300; id++)
            KnownCarPark(
              carPark: testCarPark(id: id),
              listedAt: loadedAt,
            ),
        ]),
      );
    });

    final damages = <String, void Function(List<int> bytes)>{
      'is not a database': (bytes) => bytes.fillRange(0, bytes.length, 7),
      'has a broken page': (bytes) => bytes.fillRange(4096 * 3, 4096 * 4, 0),
      'is cut off': (bytes) => bytes.length ~/= 2,
    };
    for (final MapEntry(key: problem, value: damage) in damages.entries) {
      test('that $problem is replaced, and saves again', () async {
        await saveAll();
        final bytes = file.readAsBytesSync().toList();
        damage(bytes);
        file.writeAsBytesSync(bytes);

        await withFile((database) => database.saveSettings(mine));
        await withFile((database) async {
          expect(await database.loadSettings(), mine);
          expect(await database.watchRecentDestinations().first, isEmpty);
          expect(await database.loadCity(), isNull);
        });
      });
    }

    test('is never one that is only in use', () async {
      await saveAll();
      await withFile((other) async {
        await other.customStatement('BEGIN EXCLUSIVE');
        await withFile((database) => database.loadSettings());
        await other.customStatement('ROLLBACK');
      });

      await withFile((database) async {
        expect(await database.loadSettings(), mine);
        expect(await database.watchRecentDestinations().first, [moda]);
      });
    });
  });
}

class _Version(@override final int schemaVersion) extends QueryExecutorUser {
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

/// Opens the [file] like the app does.
AppDatabase _open(File file) =>
    AppDatabase(NativeDatabase(file, setup: AppDatabase.fileOptions.setup));
