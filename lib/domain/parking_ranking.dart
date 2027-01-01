import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

/// The car parks of [city] that match [search] if it is [now], best first.
List<ParkingOption> findParkingOptions(
  CityParking city,
  ParkingSearch search, {
  required DateTime now,
}) {
  final near = city.near(
    search.destination.location,
    radiusInMeters: search.radiusInMeters,
  );
  return rankParkingOptions([
    for (final known in near) ParkingOption.evaluate(known, search, now: now),
  ]);
}

/// Sorts by price, then by distance. Unknown prices come last, and after them
/// the car parks that are not open for the whole stay.
List<ParkingOption> rankParkingOptions(Iterable<ParkingOption> options) {
  return options.toList()..sort(_compare);
}

int _compare(ParkingOption a, ParkingOption b) {
  if (a.isOpenForStay != b.isOpenForStay) return a.isOpenForStay ? -1 : 1;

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
