import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/limited_concurrency.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

typedef _Loaded<T> = ({T data, DateTime at});

/// Finds car parks and keeps the loaded data in memory for a while.
class ParkingRepository {
  ParkingRepository(this._api, {this._now = DateTime.now});

  static const _maxParallelRequests = 4;

  /// The source updates free spaces about this often.
  static const _listLifetime = Duration(minutes: 5);

  /// Prices rarely change.
  static const _detailLifetime = Duration(hours: 24);

  final IsparkApi _api;
  final DateTime Function() _now;

  _Loaded<List<CarPark>>? _list;
  final _details = <int, _Loaded<CarParkDetail>>{};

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
    await _loadMissingDetails(carParks);

    final arrival = _now();
    return rankParkingOptions([
      for (final carPark in carParks)
        ParkingOption.evaluate(
          carPark: carPark,
          detail: _details[carPark.id]?.data,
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
    final carPark = option.carPark;
    final detail = await _api.fetchCarParkDetail(carPark.id);
    if (detail == null) return option;

    _details[carPark.id] = (data: detail, at: _now());
    return ParkingOption.evaluate(
      carPark: carPark,
      detail: detail,
      destination: search.destination.location,
      arrival: _now(),
      stay: search.stay,
      isDetailFresh: true,
    );
  }

  Future<List<CarPark>> _loadList({required bool refresh}) async {
    final saved = _list;
    if (!refresh && saved != null && _isRecent(saved, _listLifetime)) {
      return saved.data;
    }
    final carParks = await _api.fetchCarParks();
    _list = (data: carParks, at: _now());
    return carParks;
  }

  Future<void> _loadMissingDetails(List<CarPark> carParks) async {
    final missing = carParks.where((carPark) {
      final saved = _details[carPark.id];
      return saved == null || !_isRecent(saved, _detailLifetime);
    }).toList();

    ApiException? error;
    await forEachLimited(missing, limit: _maxParallelRequests, (carPark) async {
      try {
        final detail = await _api.fetchCarParkDetail(carPark.id);
        if (detail != null) _details[carPark.id] = (data: detail, at: _now());
      } on ApiException catch (exception) {
        error = exception;
      }
    });

    final hasAnyDetail = carParks.any((park) => _details.containsKey(park.id));
    if (error != null && !hasAnyDetail) throw error!;
  }

  bool _isRecent(_Loaded<Object> loaded, Duration lifetime) {
    return _now().difference(loaded.at) < lifetime;
  }
}
