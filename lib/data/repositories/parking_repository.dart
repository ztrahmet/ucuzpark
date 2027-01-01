import 'dart:async';

import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/limiter.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/loaded.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

/// Knows the car parks of the city.
///
/// The "watch" methods show what is known, and never fail or load anything. The
/// "load" methods get the latest data from the internet, which everyone who
/// watches then sees. They throw an [ApiException] if some of it is missing.
class ParkingRepository {
  ParkingRepository(this._api, this._database, {this._now = DateTime.now});

  /// The source updates free spaces about this often.
  static const _listLifetime = Duration(minutes: 5);

  final IsparkApi _api;
  final AppDatabase _database;
  final DateTime Function() _now;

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

  /// The car park with this [id], judged for [search]. Nothing until it is
  /// known.
  Stream<ParkingOption> watchCarPark(int id, ParkingSearch search) {
    return _watch((city) {
      final known = city[id];
      if (known == null) return null;
      return ParkingOption.evaluate(known, search, now: _now());
    });
  }

  /// Loads what is missing or old for [search]. With [refresh], free spaces are
  /// loaded again even if they are recent.
  Future<void> loadParking(ParkingSearch search, {bool refresh = false}) async {
    await _restored;
    final listedAt = _city.listedAt;
    if (refresh ||
        listedAt == null ||
        !listedAt.isRecent(_listLifetime, now: _now())) {
      await _loadList();
    }

    final outdated = _city
        .near(
          search.destination.location,
          radiusInMeters: search.radiusInMeters,
        )
        .where((known) => known.needsDetail(now: _now()))
        .map((known) => known.carPark.id);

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

    await Future.wait([
      for (final id in outdated.toList()) _limiter.run(() => load(id)),
    ]);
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
      final list = (data: await _api.fetchCarParks(), loadedAt: _utcNow());
      _show(_city.withList(list));
      await _database.saveCity(_city);
    });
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
    return _requests[request] ??= load().whenComplete(() {
      unawaited(_requests.remove(request));
    });
  }

  DateTime _utcNow() => _now().toUtc();
}
