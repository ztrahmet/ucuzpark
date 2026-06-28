import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';

/// The car parks at most [radiusInMeters] away from [center], nearest first.
List<CarPark> carParksNear(
  GeoPoint center,
  Iterable<CarPark> carParks, {
  required double radiusInMeters,
}) {
  final distances = {
    for (final carPark in carParks) carPark: carPark.location.metersTo(center),
  }..removeWhere((_, meters) => meters > radiusInMeters);

  return distances.keys.toList()
    ..sort((a, b) => distances[a]!.compareTo(distances[b]!));
}

/// Sorts by price, then by distance. Unknown prices come last.
List<ParkingOption> rankParkingOptions(Iterable<ParkingOption> options) {
  return options.toList()..sort(_compare);
}

int _compare(ParkingOption a, ParkingOption b) {
  final byPrice = switch ((a.kurus, b.kurus)) {
    (final int a, final int b) => a.compareTo(b),
    (null, null) => 0,
    (null, _) => 1,
    (_, null) => -1,
  };
  if (byPrice != 0) return byPrice;

  final byDistance = a.meters.compareTo(b.meters);
  if (byDistance != 0) return byDistance;

  // Keeps the order the same after every refresh.
  return a.carPark.id.compareTo(b.carPark.id);
}
