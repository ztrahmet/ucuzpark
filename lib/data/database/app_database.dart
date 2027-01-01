import 'dart:convert';
import 'dart:developer';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

part 'app_database.g.dart';

/// Data together with the time when it was loaded from the internet.
typedef Saved<T> = ({T data, DateTime loadedAt});

extension SavedAge<T> on Saved<T> {
  /// Whether this was loaded less than [lifetime] ago.
  bool isRecent(Duration lifetime, {required DateTime now}) {
    final age = now.difference(loadedAt);
    // Negative after the clock of the phone was set back.
    return !age.isNegative && age < lifetime;
  }
}

/// The latest list of all car parks.
@DataClassName('CarParkRow')
class CarParkRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get type => textEnum<CarParkType>()();
  IntColumn get capacity => integer()();
  IntColumn get listedFreeSpaces => integer()();
  TextColumn get workHours => text()();
  IntColumn get freeMinutes => integer()();
  DateTimeColumn get loadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DetailRow')
class DetailRows extends Table {
  IntColumn get carParkId => integer()();
  TextColumn get address => text()();
  TextColumn get tariff => text()();
  IntColumn get freeSpaces => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get loadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {carParkId};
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
@DriftDatabase(tables: [CarParkRows, DetailRows, PlaceSearchRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ucuzpark'));

  static const _maxPlaceSearches = 100;

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(placeSearchRows);
      if (from < 3) {
        // Only a copy, so it is loaded again instead of converted.
        await migrator.deleteTable(carParkRows.actualTableName);
        await migrator.createTable(carParkRows);
      }
    },
  );

  /// Replaces the saved list, so car parks that no longer exist disappear.
  Future<void> saveCarParks(Saved<List<CarPark>> carParks) {
    return _tryOrNull(
      () => transaction(() async {
        await delete(carParkRows).go();
        await batch((batch) {
          batch.insertAll(carParkRows, [
            for (final carPark in carParks.data)
              CarParkRowsCompanion.insert(
                id: Value(carPark.id),
                name: carPark.name,
                latitude: carPark.location.latitude,
                longitude: carPark.location.longitude,
                type: carPark.type,
                capacity: carPark.capacity,
                listedFreeSpaces: carPark.listedFreeSpaces,
                workHours: carPark.workHours,
                freeMinutes: carPark.freeMinutes,
                loadedAt: carParks.loadedAt,
              ),
          ]);
        });
      }),
    );
  }

  /// Returns null if no list has been saved yet.
  Future<Saved<List<CarPark>>?> loadCarParks() async {
    final rows = await _tryOrNull(select(carParkRows).get);
    if (rows == null || rows.isEmpty) return null;

    return (
      loadedAt: rows.first.loadedAt,
      data: [
        for (final row in rows)
          CarPark(
            id: row.id,
            name: row.name,
            location: GeoPoint(row.latitude, row.longitude),
            type: row.type,
            capacity: row.capacity,
            listedFreeSpaces: row.listedFreeSpaces,
            workHours: row.workHours,
            freeMinutes: row.freeMinutes,
          ),
      ],
    );
  }

  Future<void> saveDetail(Saved<CarParkDetail> detail) {
    final (:data, :loadedAt) = detail;
    return _tryOrNull(
      () => into(detailRows).insertOnConflictUpdate(
        DetailRowsCompanion.insert(
          carParkId: Value(data.carParkId),
          address: data.address,
          tariff: data.tariff,
          freeSpaces: Value(data.freeSpaces?.count),
          updatedAt: Value(data.freeSpaces?.measuredAt),
          loadedAt: loadedAt,
        ),
      ),
    );
  }

  /// The saved details of the given car parks by id. Some may be missing.
  Future<Map<int, Saved<CarParkDetail>>> loadDetails(Iterable<int> ids) async {
    final query = select(detailRows)..where((row) => row.carParkId.isIn(ids));
    final rows = await _tryOrNull(query.get);

    return {
      for (final row in rows ?? const <DetailRow>[])
        row.carParkId: (
          loadedAt: row.loadedAt,
          data: CarParkDetail(
            carParkId: row.carParkId,
            address: row.address,
            tariff: row.tariff,
            freeSpaces: switch (row) {
              DetailRow(:final freeSpaces?, :final updatedAt?) => FreeSpaces(
                freeSpaces,
                measuredAt: updatedAt,
              ),
              _ => null,
            },
          ),
        ),
    };
  }

  /// Saves the [places] that [text] found, and forgets the oldest searches.
  Future<void> savePlaces(String text, Saved<List<Place>> places) {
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
  Future<Saved<List<Place>>?> loadPlaces(String text) async {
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
