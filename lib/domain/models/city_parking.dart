import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/loaded.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

/// Everything the app knows about the car parks of the city.
class CityParking extends Equatable {
  const CityParking(this._carParks, {required this.listedAt});

  /// Before anything has been loaded.
  const CityParking.unknown() : _carParks = const {}, listedAt = null;

  final Map<int, KnownCarPark> _carParks;

  /// When the list of all car parks was loaded. Null before the first time.
  final DateTime? listedAt;

  Iterable<KnownCarPark> get carParks => _carParks.values;

  KnownCarPark? operator [](int id) => _carParks[id];

  /// Replaces the list, so car parks that no longer exist disappear.
  CityParking withList(Loaded<List<ListedCarPark>> list) {
    final (:data, :loadedAt) = list;
    return CityParking({
      for (final listed in data)
        listed.carPark.id:
            (_carParks[listed.carPark.id] ??
                    KnownCarPark(carPark: listed.carPark, listedAt: loadedAt))
                .withListed((data: listed, loadedAt: loadedAt)),
    }, listedAt: loadedAt);
  }

  CityParking withDetail(int id, Loaded<DetailAnswer> answer) {
    final carPark = _carParks[id];
    if (carPark == null) return this;
    return CityParking({
      ..._carParks,
      id: carPark.withDetail(answer),
    }, listedAt: listedAt);
  }

  /// The car parks at most [radiusInMeters] away from [center], nearest first.
  /// If there are none, only the nearest one.
  List<KnownCarPark> near(GeoPoint center, {required int radiusInMeters}) {
    final byDistance = [
      for (final known in carParks)
        (known: known, meters: known.carPark.location.metersTo(center)),
    ]..sort((a, b) => a.meters.compareTo(b.meters));

    return [
      for (final (index, item) in byDistance.indexed)
        if (index == 0 || item.meters <= radiusInMeters) item.known,
    ];
  }

  @override
  List<Object?> get props => [_carParks, listedAt];
}
