import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/limited_concurrency.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_results.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

/// Finds car parks. Loaded data is saved, and used again while it is recent.
class ParkingRepository {
  ParkingRepository(this._api, this._database, {this._now = DateTime.now});

  static const _maxParallelRequests = 4;

  /// The source updates free spaces about this often.
  static const _listLifetime = Duration(minutes: 5);

  /// Prices rarely change.
  static const _detailLifetime = Duration(hours: 24);

  final IsparkApi _api;
  final AppDatabase _database;
  final DateTime Function() _now;

  /// Returns the car parks that match [search], best first.
  ///
  /// With [refresh], free spaces are loaded again even if they are recent. If
  /// loading fails, the results come from saved data, however old it is.
  ///
  /// Throws an [ApiException] if there is nothing useful to show. If only some
  /// details are missing, those options have no detail.
  Future<ParkingResults> findParking(
    ParkingSearch search, {
    bool refresh = false,
  }) async {
    final (:list, :error) = await _loadList(refresh: refresh);
    final carParks = carParksNear(
      search.destination.location,
      list.data,
      radiusInMeters: search.radius.meters,
    );
    // After an error, trying again for every car park would take too long.
    final details = error == null
        ? await _loadDetails(carParks)
        : await _savedDetails(carParks);
    if (error != null && details.isEmpty && carParks.isNotEmpty) throw error;

    final arrival = _now();
    return ParkingResults(
      loadedAt: list.loadedAt,
      error: error,
      options: rankParkingOptions([
        for (final carPark in carParks)
          ParkingOption.evaluate(
            carPark: carPark,
            detail: details[carPark.id]?.data,
            destination: search.destination.location,
            arrival: arrival,
            stay: search.stay,
            listLoadedAt: list.loadedAt,
          ),
      ]),
    );
  }

  /// Loads the detail of [option] again, for the latest price and free spaces.
  ///
  /// Throws an [ApiException] when loading fails.
  Future<ParkingOption> refreshOption(
    ParkingOption option,
    ParkingSearch search,
  ) async {
    final detail = await _fetchDetail(option.carPark.id);
    if (detail == null) return option;

    return ParkingOption.evaluate(
      carPark: option.carPark,
      detail: detail.data,
      destination: search.destination.location,
      arrival: _now(),
      stay: search.stay,
      listLoadedAt: null,
    );
  }

  /// Returns the saved list with an error if the latest cannot be loaded.
  Future<({Saved<List<CarPark>> list, ApiException? error})> _loadList({
    required bool refresh,
  }) async {
    final saved = await _database.loadCarParks();
    if (!refresh && saved != null && _isRecent(saved, _listLifetime)) {
      return (list: saved, error: null);
    }

    try {
      final list = (data: await _api.fetchCarParks(), loadedAt: _utcNow());
      await _database.saveCarParks(list);
      return (list: list, error: null);
    } on ApiException catch (error) {
      if (saved == null) rethrow;
      return (list: saved, error: error);
    }
  }

  Future<Map<int, Saved<CarParkDetail>>> _savedDetails(List<CarPark> carParks) {
    return _database.loadDetails(carParks.map((carPark) => carPark.id));
  }

  /// Returns the details of [carParks] by id, and loads those that are missing
  /// or old. A detail that cannot be loaded keeps its old value, if any.
  Future<Map<int, Saved<CarParkDetail>>> _loadDetails(
    List<CarPark> carParks,
  ) async {
    final details = await _savedDetails(carParks);
    final outdated = [
      for (final CarPark(:id) in carParks)
        if (details[id] case final detail
            when detail == null || !_isRecent(detail, _detailLifetime))
          id,
    ];

    ApiException? error;
    await forEachLimited(outdated, limit: _maxParallelRequests, (id) async {
      // Without a connection, the other requests would only fail as well.
      if (error is NoConnectionException) return;
      try {
        final detail = await _fetchDetail(id);
        if (detail != null) details[id] = detail;
      } on ApiException catch (exception) {
        error = exception;
      }
    });

    if (error != null && details.isEmpty) throw error!;
    return details;
  }

  Future<Saved<CarParkDetail>?> _fetchDetail(int id) async {
    final data = await _api.fetchCarParkDetail(id);
    if (data == null) return null;

    final detail = (data: data, loadedAt: _utcNow());
    await _database.saveDetail(detail);
    return detail;
  }

  DateTime _utcNow() => _now().toUtc();

  bool _isRecent(Saved<Object> saved, Duration lifetime) {
    return _now().difference(saved.loadedAt) < lifetime;
  }
}
