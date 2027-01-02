import 'dart:async';

import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/http/limiter.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/ispark/park_and_ride_parser.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/loaded.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

/// Knows the car parks of the city.
///
/// The "watch" methods show what is known, and never fail or load anything. The
/// "load" methods get the latest data from the internet, which everyone who
/// watches then sees. They throw an [ApiException] if some of it is missing.
class ParkingRepository(
  final IsparkApi _api,
  final AppDatabase _database,
  final Connection _connection, {
  final DateTime Function() _now = DateTime.now,
}) {
  /// The source updates free spaces about this often.
  static const _listLifetime = Duration(minutes: 5);

  static const _parkAndRideLimit = Duration(seconds: 4);

  /// The database only keeps a copy of this for the next start.
  CityParking _city = const CityParking.unknown();
  late final Future<void> _restored = _restore();

  // Sync, so that everyone knows the new data before the loading ends.
  final _changes = StreamController<void>.broadcast(sync: true);

  /// Shared by all pages and searches, to be polite to the service.
  final _limiter = Limiter(4);

  /// The requests that are running, so that nobody sends the same one again.
  final _requests = <String, Future<void>>{};

  /// The car parks that match [search], best first. Nothing until the list of
  /// car parks is known.
  Stream<List<ParkingOption>> watchParking(ParkingSearch search) {
    return _watch((city) {
      if (city.listedAt == null) return null;
      return findParkingOptions(city, search, now: _now());
    });
  }

  /// All car parks of the city, judged for a [visit]. Nothing until the list of
  /// car parks is known.
  Stream<List<ParkingOption>> watchCity(Visit visit) {
    return _watch((city) {
      if (city.listedAt == null) return null;
      final now = _now();
      return [
        for (final known in city.carParks)
          ParkingOption.evaluate(known, visit, now: now),
      ];
    });
  }

  /// The car park with this [id], judged for a [visit]. Nothing until it is
  /// known.
  Stream<ParkingOption> watchCarPark(
    int id,
    Visit visit, {
    GeoPoint? destination,
    bool usesParkAndRide = false,
  }) {
    return _watch((city) {
      final known = city[id];
      if (known == null) return null;
      return ParkingOption.evaluate(
        known,
        visit,
        now: _now(),
        destination: destination,
        usesParkAndRide: usesParkAndRide,
      );
    });
  }

  /// Loads the list of car parks with their free spaces, if it is missing or
  /// old. With [refresh], it is loaded in any case.
  Future<void> loadCity({bool refresh = false}) async {
    await _restored;
    final listedAt = _city.listedAt;
    if (refresh ||
        listedAt == null ||
        !listedAt.isRecent(_listLifetime, now: _now())) {
      await _loadList();
    }
  }

  /// Loads what is missing or old for [search]. With [refresh], free spaces are
  /// loaded again even if they are recent.
  Future<void> loadParking(ParkingSearch search, {bool refresh = false}) async {
    await loadCity(refresh: refresh);

    // If one fails, the others are still loaded.
    ApiException? error;
    Future<void> load(int id) async {
      // Without a connection, the other requests would only fail as well.
      if (error is NoConnectionException) return;
      // Another search may have loaded it while this one waited for its turn.
      if (!(_city[id]?.needsDetail(now: _now()) ?? false)) return;
      try {
        await _loadDetail(id);
      } on ApiException catch (exception) {
        error = exception;
      }
    }

    final asked = <int>{};
    while (error == null) {
      final missing = [
        for (final known in findMissingDetails(_city, search, now: _now()))
          // The service may not know it, so it is not asked twice.
          if (asked.add(known.carPark.id)) known.carPark.id,
      ];
      if (missing.isEmpty) break;
      await Future.wait([
        for (final id in missing) _limiter.run(() => load(id)),
      ]);
    }
    if (error case final error?) throw error;
  }

  /// Loads the latest detail of the car park with this [id].
  Future<void> loadCarPark(int id) async {
    await _restored;
    if (_city.listedAt == null) await _loadList();
    if (_city[id] == null) throw const UnexpectedResponseException();

    await _loadDetail(id);
  }

  Stream<T> _watch<T extends Object>(T? Function(CityParking city) judge) {
    return Stream.multi((listener) async {
      await _restored;
      // The page may have been closed in the meantime.
      if (!listener.hasListener) return;

      void show() {
        if (judge(_city) case final result?) listener.addSync(result);
      }

      show();
      listener.onCancel = _changes.stream.listen((_) => show()).cancel;
    });
  }

  Future<void> _restore() async {
    _city = await _database.loadCity() ?? _city;
  }

  Future<void> _loadList() {
    return _once('list', () async {
      final parkAndRide = _fetchParkAndRide();
      final listed = await _api.fetchCarParks();
      final extra = await parkAndRide;

      final names = {
        for (final (:carPark, freeSpaces: _) in listed) carPark.name,
      };
      _show(
        _city.withList(
          (
            data: [
              ...listed,
              ...?extra?.where((other) => !names.contains(other.carPark.name)),
            ],
            loadedAt: _utcNow(),
          ),
          keepIf: extra == null
              ? (carPark) => ParkAndRideId.isOne(carPark.id)
              : null,
        ),
      );
      await _database.saveCity(_city);
    });
  }

  /// Returns null if the service does not answer soon. Nearly all of its car
  /// parks are in the normal list too, so nobody should wait for it.
  Future<List<ListedCarPark>?> _fetchParkAndRide() async {
    try {
      return await _api.fetchParkAndRide().timeout(_parkAndRideLimit);
    } on ApiException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<void> _loadDetail(int id) {
    return _once('detail $id', () async {
      final answer = await _api.fetchCarParkDetail(id);
      if (answer == null) return;

      _show(_city.withDetail(id, (data: answer, loadedAt: _utcNow())));
      // It may have left the list in the meantime.
      if (_city[id] case final known?) await _database.saveCarPark(known);
    });
  }

  void _show(CityParking city) {
    _city = city;
    _changes.add(null);
  }

  Future<void> _once(String request, Future<void> Function() load) {
    return _requests[request] ??= _connection.watch(load).whenComplete(() {
      unawaited(_requests.remove(request));
    });
  }

  DateTime _utcNow() => _now().toUtc();
}
