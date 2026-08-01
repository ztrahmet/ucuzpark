import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

part 'app_database.g.dart';

/// Data together with the time when it was loaded from the internet.
typedef Saved<T> = ({T data, DateTime loadedAt});

/// The latest list of all car parks.
@DataClassName('CarParkRow')
class CarParkRows extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get district => text()();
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

/// Everything the app remembers after it is closed.
@DriftDatabase(tables: [CarParkRows, DetailRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ucuzpark'));

  @override
  int get schemaVersion => 1;

  /// Replaces the saved list, so car parks that no longer exist disappear.
  Future<void> saveCarParks(Saved<List<CarPark>> carParks) {
    return transaction(() async {
      await delete(carParkRows).go();
      await batch((batch) {
        batch.insertAll(carParkRows, [
          for (final carPark in carParks.data)
            CarParkRowsCompanion.insert(
              id: Value(carPark.id),
              name: carPark.name,
              district: carPark.district,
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
    });
  }

  /// Returns null if no list has been saved yet.
  Future<Saved<List<CarPark>>?> loadCarParks() async {
    final rows = await select(carParkRows).get();
    if (rows.isEmpty) return null;

    return (
      loadedAt: rows.first.loadedAt,
      data: [
        for (final row in rows)
          CarPark(
            id: row.id,
            name: row.name,
            district: row.district,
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
    return into(detailRows).insertOnConflictUpdate(
      DetailRowsCompanion.insert(
        carParkId: Value(data.carParkId),
        address: data.address,
        tariff: data.tariff,
        freeSpaces: Value(data.freeSpaces),
        updatedAt: Value(data.updatedAt),
        loadedAt: loadedAt,
      ),
    );
  }

  /// The saved details of the given car parks by id. Some may be missing.
  Future<Map<int, Saved<CarParkDetail>>> loadDetails(Iterable<int> ids) async {
    final query = select(detailRows)..where((row) => row.carParkId.isIn(ids));

    return {
      for (final row in await query.get())
        row.carParkId: (
          loadedAt: row.loadedAt,
          data: CarParkDetail(
            carParkId: row.carParkId,
            address: row.address,
            tariff: row.tariff,
            freeSpaces: row.freeSpaces,
            updatedAt: row.updatedAt,
          ),
        ),
    };
  }
}
