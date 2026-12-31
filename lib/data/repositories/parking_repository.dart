import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/limited_concurrency.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

/// The car parks near a destination, with the saved details by id.
typedef _Nearby = ({
  Saved<List<CarPark>> list,
  List<CarPark> carParks,
  Map<int, Saved<CarParkDetail>> details,
});

/// Finds car parks.
///
/// Everything that is loaded gets saved. So both streams first show what is
/// saved, and then the latest data. They end with an [ApiException] if some of
/// the latest data could not be loaded.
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

  /// The car parks that match [search], best first.
  ///
  /// With [refresh], free spaces are loaded again even if they are recent.
  Stream<List<ParkingOption>> findParking(
    ParkingSearch search, {
    bool refresh = false,
  }) async* {
    final savedList = await _database.loadCarParks();
    final mustLoadList =
        refresh || savedList == null || !_isListRecent(savedList);
    var nearby = savedList == null ? null : await _nearby(savedList, search);

    // Without all prices, the best car park could be the wrong one.
    final hasAllPrices =
        nearby != null && nearby.details.length == nearby.carParks.length;
    if (hasAllPrices && (mustLoadList || _outdatedDetails(nearby).isNotEmpty)) {
      yield _evaluateAll(nearby, search);
    }

    ApiException? error;
    try {
      if (nearby == null || mustLoadList) {
        nearby = await _nearby(await _fetchList(), search);
      }
      await _updateDetails(nearby);
    } on ApiException catch (exception) {
      error = exception;
    }

    if (nearby != null && (error == null || _isUseful(nearby))) {
      yield _evaluateAll(nearby, search);
    }
    if (error != null) throw error;
  }

  /// The car park with this [id], judged for [search].
  Stream<ParkingOption> findCarPark(int id, ParkingSearch search) async* {
    final list = await _database.loadCarParks() ?? await _fetchList();
    final carPark = list.data.where((carPark) => carPark.id == id).firstOrNull;
    if (carPark == null) throw const UnexpectedResponseException();

    final details = await _database.loadDetails([id]);
    yield _evaluate(carPark, details[id], list, search);

    final latest = await _fetchDetail(id);
    if (latest != null) yield _evaluate(carPark, latest, list, search);
  }

  Future<_Nearby> _nearby(
    Saved<List<CarPark>> list,
    ParkingSearch search,
  ) async {
    final carParks = carParksNear(
      search.destination.location,
      list.data,
      radiusInMeters: search.radius.meters,
    );
    final details = await _database.loadDetails(
      carParks.map((carPark) => carPark.id),
    );
    return (list: list, carParks: carParks, details: details);
  }

  /// Whether there is a price to show, or certainly no car park.
  bool _isUseful(_Nearby nearby) {
    return nearby.details.isNotEmpty || nearby.carParks.isEmpty;
  }

  /// The ids of the car parks whose detail is missing or old.
  List<int> _outdatedDetails(_Nearby nearby) {
    return [
      for (final CarPark(:id) in nearby.carParks)
        if (nearby.details[id] case final detail
            when detail == null || !_isDetailRecent(detail))
          id,
    ];
  }

  /// Loads missing and old details into [nearby]. If one fails, the others are
  /// still loaded before this throws.
  Future<void> _updateDetails(_Nearby nearby) async {
    ApiException? error;
    await forEachLimited(
      _outdatedDetails(nearby),
      limit: _maxParallelRequests,
      (id) async {
        // Without a connection, the other requests would only fail as well.
        if (error is NoConnectionException) return;
        try {
          final detail = await _fetchDetail(id);
          if (detail != null) nearby.details[id] = detail;
        } on ApiException catch (exception) {
          error = exception;
        }
      },
    );
    if (error case final error?) throw error;
  }

  List<ParkingOption> _evaluateAll(_Nearby nearby, ParkingSearch search) {
    return rankParkingOptions([
      for (final carPark in nearby.carParks)
        _evaluate(carPark, nearby.details[carPark.id], nearby.list, search),
    ]);
  }

  ParkingOption _evaluate(
    CarPark carPark,
    Saved<CarParkDetail>? detail,
    Saved<List<CarPark>> list,
    ParkingSearch search,
  ) {
    final isDetailOlder =
        detail == null || detail.loadedAt.isBefore(list.loadedAt);

    return ParkingOption.evaluate(
      carPark: carPark,
      detail: detail?.data,
      // Both know the free spaces, so the one that was loaded last counts.
      freeSpaces: isDetailOlder
          ? carPark.freeSpaces(
              list.loadedAt,
              hasBeenMeasured: detail?.data.freeSpaces != null,
            )
          : detail.data.freeSpaces,
      dataFrom: detail != null && isDetailOlder && !_isDetailRecent(detail)
          ? detail.loadedAt
          : list.loadedAt,
      search: search,
      arrival: _now(),
    );
  }

  Future<Saved<List<CarPark>>> _fetchList() async {
    final list = (data: await _api.fetchCarParks(), loadedAt: _utcNow());
    await _database.saveCarParks(list);
    return list;
  }

  /// Returns null if there is no car park with this [id].
  Future<Saved<CarParkDetail>?> _fetchDetail(int id) async {
    final data = await _api.fetchCarParkDetail(id);
    if (data == null) return null;

    final detail = (data: data, loadedAt: _utcNow());
    await _database.saveDetail(detail);
    return detail;
  }

  bool _isListRecent(Saved<List<CarPark>> list) {
    return list.isRecent(_listLifetime, now: _now());
  }

  bool _isDetailRecent(Saved<CarParkDetail> detail) {
    return detail.isRecent(_detailLifetime, now: _now());
  }

  DateTime _utcNow() => _now().toUtc();
}
