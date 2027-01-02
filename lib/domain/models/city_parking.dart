import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/loaded.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

/// Everything the app knows about the car parks of the city.
class const CityParking(
  final Map<int, KnownCarPark> _carParks, {

  /// When the list of all car parks was loaded. Null before the first time.
  required final DateTime? listedAt,
}) extends Equatable {
  /// Before anything has been loaded.
  const new unknown() : this(const {}, listedAt: null);

  Iterable<KnownCarPark> get carParks => _carParks.values;

  KnownCarPark? operator [](int id) => _carParks[id];

  /// Replaces the list, so car parks that no longer exist disappear. Others may
  /// stay with [keepIf], such as those whose source did not answer.
  CityParking withList(
    Loaded<List<ListedCarPark>> list, {
    bool Function(CarPark carPark)? keepIf,
  }) {
    final (:data, :loadedAt) = list;
    return CityParking({
      if (keepIf != null)
        for (final known in carParks)
          if (keepIf(known.carPark)) known.carPark.id: known,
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

  @override
  List<Object?> get props => [_carParks, listedAt];
}
