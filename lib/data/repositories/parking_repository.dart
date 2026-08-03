import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/limited_concurrency.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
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
  /// With [refresh], free spaces are loaded again even if they are recent.
  /// Throws an [ApiException] if there is nothing useful to show. If only some
  /// details are missing, those options have no detail.
  Future<List<ParkingOption>> findParking(
    ParkingSearch search, {
    bool refresh = false,
  }) async {
    final carParks = carParksNear(
      search.destination.location,
      await _loadList(refresh: refresh),
      radiusInMeters: search.radius.meters,
    );
    final details = await _loadDetails(carParks);

    final arrival = _now();
    return rankParkingOptions([
      for (final carPark in carParks)
        ParkingOption.evaluate(
          carPark: carPark,
          detail: details[carPark.id],
          destination: search.destination.location,
          arrival: arrival,
          stay: search.stay,
        ),
    ]);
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
      detail: detail,
      destination: search.destination.location,
      arrival: _now(),
      stay: search.stay,
      isDetailFresh: true,
    );
  }

  Future<List<CarPark>> _loadList({required bool refresh}) async {
    if (!refresh) {
      final saved = await _database.loadCarParks();
      if (saved != null && _isRecent(saved, _listLifetime)) return saved.data;
    }

    final carParks = await _api.fetchCarParks();
    await _database.saveCarParks((data: carParks, loadedAt: _now().toUtc()));
    return carParks;
  }

  /// Returns the details of [carParks] by id, and loads those that are missing
  /// or old. A detail that cannot be loaded keeps its old value, if any.
  Future<Map<int, CarParkDetail>> _loadDetails(List<CarPark> carParks) async {
    final saved = await _database.loadDetails(carParks.map((park) => park.id));
    final details = {
      for (final MapEntry(key: id, :value) in saved.entries) id: value.data,
    };
    final outdated = [
      for (final CarPark(:id) in carParks)
        if (saved[id] case final detail
            when detail == null || !_isRecent(detail, _detailLifetime))
          id,
    ];

    ApiException? error;
    await forEachLimited(outdated, limit: _maxParallelRequests, (id) async {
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

  Future<CarParkDetail?> _fetchDetail(int id) async {
    final detail = await _api.fetchCarParkDetail(id);
    if (detail != null) {
      await _database.saveDetail((data: detail, loadedAt: _now().toUtc()));
    }
    return detail;
  }

  bool _isRecent(Saved<Object> saved, Duration lifetime) {
    return _now().difference(saved.loadedAt) < lifetime;
  }
}
