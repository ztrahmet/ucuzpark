import 'dart:developer';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

part 'app_database.g.dart';

/// Everything known about each car park, in one row.
@DataClassName('CarParkRow')
class CarParks extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get type => textEnum<CarParkType>()();
  IntColumn get capacity => integer()();
  TextColumn get workHours => text()();
  IntColumn get freeMinutes => integer()();
  DateTimeColumn get listedAt => dateTime()();

  /// The columns of the detail are null until it has been loaded.
  TextColumn get address => text().nullable()();
  TextColumn get tariff => text().nullable()();
  BoolColumn get isMeasured => boolean().nullable()();
  DateTimeColumn get detailLoadedAt => dateTime().nullable()();

  /// Both are null if the free spaces are unknown.
  IntColumn get freeSpaces => integer().nullable()();
  DateTimeColumn get freeSpacesMeasuredAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Places the user has chosen as a destination.
@DataClassName('RecentDestinationRow')
class RecentDestinations extends Table {
  TextColumn get name => text()();
  TextColumn get area => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  DateTimeColumn get usedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {name, latitude, longitude};
}

/// Everything the app remembers after it is closed.
///
/// The app also works without it. So if the database has a problem, such as a
/// full disk, nothing is saved or found, but nobody sees an error.
@DriftDatabase(tables: [CarParks, RecentDestinations])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ucuzpark', native: fileOptions));

  /// A damaged file would never save anything again, so it is replaced by an
  /// empty one. This runs when the file is opened, before anything else.
  static final fileOptions = DriftNativeOptions(
    setup: (database) {
      try {
        final check = database.select('PRAGMA quick_check(1)');
        if (check.single.values.single == 'ok') return;
      } on SqliteException catch (error) {
        // Other problems pass, such as a file that is in use.
        if (!_isDamage(error)) return;
      }
      final main = database.select('PRAGMA database_list').first;
      File(main['file'] as String).writeAsBytesSync(const []);
    },
  );

  /// SQLITE_CORRUPT or SQLITE_NOTADB.
  static bool _isDamage(SqliteException error) =>
      error.resultCode == 11 || error.resultCode == 26;

  static const _maxRecentDestinations = 10;

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      // Car parks are only copies, so they are loaded again instead of
      // converted. The destinations of the user must be kept.
      if (from < 4) {
        await migrator.deleteTable('car_park_rows');
        await migrator.deleteTable('detail_rows');
        await migrator.createTable(carParks);
      }
      if (from < 5) {
        await migrator.deleteTable('place_search_rows');
        await migrator.createTable(recentDestinations);
      }
    },
  );

  /// Returns null if nothing has been saved yet.
  Future<CityParking?> loadCity() async {
    final rows = await _tryOrNull(select(carParks).get);
    if (rows == null || rows.isEmpty) return null;

    return CityParking({
      for (final row in rows) row.id: _read(row),
    }, listedAt: rows.first.listedAt);
  }

  /// Replaces all car parks, so those that no longer exist disappear.
  Future<void> saveCity(CityParking city) {
    return _tryOrNull(
      () => transaction(() async {
        await delete(carParks).go();
        await batch((batch) {
          batch.insertAll(carParks, city.carParks.map(_write));
        });
      }),
    );
  }

  Future<void> saveCarPark(KnownCarPark known) {
    return _tryOrNull(
      () => into(carParks).insertOnConflictUpdate(_write(known)),
    );
  }

  static KnownCarPark _read(CarParkRow row) {
    return KnownCarPark(
      carPark: CarPark(
        id: row.id,
        name: row.name,
        location: GeoPoint(row.latitude, row.longitude),
        type: row.type,
        capacity: row.capacity,
        workHours: row.workHours,
        freeMinutes: row.freeMinutes,
      ),
      listedAt: row.listedAt,
      detail: switch (row) {
        CarParkRow(
          :final address?,
          :final tariff?,
          :final isMeasured?,
          :final detailLoadedAt?,
        ) =>
          (
            data: CarParkDetail(
              address: address,
              tariff: tariff,
              isMeasured: isMeasured,
            ),
            loadedAt: detailLoadedAt,
          ),
        _ => null,
      },
      freeSpaces: switch (row) {
        CarParkRow(:final freeSpaces?, :final freeSpacesMeasuredAt?) =>
          FreeSpaces(freeSpaces, measuredAt: freeSpacesMeasuredAt),
        _ => null,
      },
    );
  }

  static CarParkRow _write(KnownCarPark known) {
    final KnownCarPark(:carPark, :listedAt, :detail, :freeSpaces) = known;
    return CarParkRow(
      id: carPark.id,
      name: carPark.name,
      latitude: carPark.location.latitude,
      longitude: carPark.location.longitude,
      type: carPark.type,
      capacity: carPark.capacity,
      workHours: carPark.workHours,
      freeMinutes: carPark.freeMinutes,
      listedAt: listedAt,
      address: detail?.data.address,
      tariff: detail?.data.tariff,
      isMeasured: detail?.data.isMeasured,
      detailLoadedAt: detail?.loadedAt,
      freeSpaces: freeSpaces?.count,
      freeSpacesMeasuredAt: freeSpaces?.measuredAt,
    );
  }

  /// The places the user has chosen, the latest first. Emits again after every
  /// change.
  Stream<List<Place>> watchRecentDestinations() {
    final query = select(recentDestinations)
      ..orderBy([(row) => OrderingTerm.desc(row.usedAt)]);
    return query.watch().handleError(_log).map((rows) {
      return [
        for (final row in rows)
          Place(
            name: row.name,
            area: row.area,
            location: GeoPoint(row.latitude, row.longitude),
          ),
      ];
    });
  }

  /// Saves [place], and forgets the oldest one if there are too many.
  Future<void> saveRecentDestination(Place place, {required DateTime usedAt}) {
    return _tryOrNull(
      () => transaction(() async {
        await into(recentDestinations).insertOnConflictUpdate(
          RecentDestinationRow(
            name: place.name,
            area: place.area,
            latitude: place.location.latitude,
            longitude: place.location.longitude,
            usedAt: usedAt,
          ),
        );

        final tooOld =
            await (select(recentDestinations)
                  ..orderBy([(row) => OrderingTerm.desc(row.usedAt)])
                  ..limit(-1, offset: _maxRecentDestinations))
                .get();
        for (final row in tooOld) {
          await delete(recentDestinations).delete(row);
        }
      }),
    );
  }

  Future<void> deleteRecentDestination(Place place) {
    final query = delete(recentDestinations)
      ..where(
        (row) =>
            row.name.equals(place.name) &
            row.latitude.equals(place.location.latitude) &
            row.longitude.equals(place.location.longitude),
      );
    return _tryOrNull(query.go);
  }

  Future<void> deleteRecentDestinations() {
    return _tryOrNull(delete(recentDestinations).go);
  }

  Future<T?> _tryOrNull<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Object catch (error, stackTrace) {
      // Not only an Exception: a saved value that cannot be read is an Error.
      _log(error, stackTrace);
      return null;
    }
  }

  static void _log(Object error, StackTrace stackTrace) {
    log('Database problem', error: error, stackTrace: stackTrace);
  }
}
