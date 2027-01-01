import 'dart:convert';
import 'dart:developer';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:ucuzpark/domain/loaded.dart';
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

/// Places that were found, together with the text that found them.
@DataClassName('PlaceSearchRow')
class PlaceSearchRows extends Table {
  TextColumn get searchText => text()();
  TextColumn get places => text().map(const PlacesConverter())();
  DateTimeColumn get loadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {searchText};
}

/// Stores places as JSON, because they are only ever read together.
class PlacesConverter extends TypeConverter<List<Place>, String> {
  const PlacesConverter();

  @override
  List<Place> fromSql(String fromDb) {
    return [
      for (final place in jsonDecode(fromDb) as List<dynamic>)
        if (place case {
          'name': final String name,
          'area': final String area,
          'latitude': final num latitude,
          'longitude': final num longitude,
        })
          Place(
            name: name,
            area: area,
            location: GeoPoint(latitude.toDouble(), longitude.toDouble()),
          ),
    ];
  }

  @override
  String toSql(List<Place> value) {
    return jsonEncode([
      for (final Place(:name, :area, :location) in value)
        {
          'name': name,
          'area': area,
          'latitude': location.latitude,
          'longitude': location.longitude,
        },
    ]);
  }
}

/// Everything the app remembers after it is closed.
///
/// These are only copies of data from the internet. So if the database has a
/// problem, such as a full disk, nothing is saved or found, but the app works.
@DriftDatabase(tables: [CarParks, PlaceSearchRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ucuzpark'));

  static const _maxPlaceSearches = 100;

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(placeSearchRows);
      if (from < 4) {
        // Only copies, so they are loaded again instead of converted.
        await migrator.deleteTable('car_park_rows');
        await migrator.deleteTable('detail_rows');
        await migrator.createTable(carParks);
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

  /// Saves the [places] that [text] found, and forgets the oldest searches.
  Future<void> savePlaces(String text, Loaded<List<Place>> places) {
    return _tryOrNull(
      () => transaction(() async {
        await into(placeSearchRows).insertOnConflictUpdate(
          PlaceSearchRowsCompanion.insert(
            searchText: text,
            places: places.data,
            loadedAt: places.loadedAt,
          ),
        );

        final newest = selectOnly(placeSearchRows)
          ..addColumns([placeSearchRows.searchText])
          ..orderBy([OrderingTerm.desc(placeSearchRows.loadedAt)])
          ..limit(_maxPlaceSearches);
        await (delete(
          placeSearchRows,
        )..where((row) => row.searchText.isNotInQuery(newest))).go();
      }),
    );
  }

  /// Returns null if [text] has not been searched for.
  Future<Loaded<List<Place>>?> loadPlaces(String text) async {
    final query = select(placeSearchRows)
      ..where((row) => row.searchText.equals(text));
    final row = await _tryOrNull(query.getSingleOrNull);

    return row == null ? null : (data: row.places, loadedAt: row.loadedAt);
  }

  Future<T?> _tryOrNull<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Object catch (error, stackTrace) {
      // Not only an Exception: a saved value that cannot be read is an Error.
      log('Database problem', error: error, stackTrace: stackTrace);
      return null;
    }
  }
}
