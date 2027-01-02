import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

/// The car parks of [city] that match [search] if it is [now], best first.
///
/// If none within the radius is a good match, the nearest good one is added.
/// So there is always a result, unless nothing is known at all.
List<ParkingOption> findParkingOptions(
  CityParking city,
  ParkingSearch search, {
  required DateTime now,
}) {
  final (:inside, :added, :nearest) = _find(city, search, now: now);
  return rankParkingOptions([
    ...inside,
    if (added != null) added else if (inside.isEmpty) ?nearest,
  ], search.order);
}

/// The car parks whose detail is needed for [findParkingOptions].
///
/// Whether one farther away is needed may depend on the others. So ask again
/// after loading, until the answer is empty.
List<KnownCarPark> findMissingDetails(
  CityParking city,
  ParkingSearch search, {
  required DateTime now,
}) {
  final (:inside, :added, nearest: _) = _find(city, search, now: now);
  return [
    for (final option in [...inside, ?added])
      if (option.known.needsDetail(now: now)) option.known,
  ];
}

/// The car parks within the radius, and the one to add if none of them is a
/// good match.
({List<ParkingOption> inside, ParkingOption? added, ParkingOption? nearest})
_find(CityParking city, ParkingSearch search, {required DateTime now}) {
  final options = [
    for (final known in city.carParks)
      ParkingOption.evaluate(
        known,
        search.visit,
        now: now,
        destination: search.destination.location,
        usesParkAndRide: search.usesParkAndRide,
      ),
  ]..sort(_byDistance);

  final inside = [
    for (final option in options)
      if (option.meters! <= search.radiusInMeters) option,
  ];
  return (
    inside: inside,
    added: inside.any((option) => option.mayBeGoodMatch)
        ? null
        : options.where((option) => option.mayBeGoodMatch).firstOrNull,
    nearest: options.firstOrNull,
  );
}

/// Sorts by what matters most to a driver: can I park there, can I leave again
/// at the end of the stay, and then the price or the distance. Unknown prices
/// come after known ones.
List<ParkingOption> rankParkingOptions(
  Iterable<ParkingOption> options,
  ResultOrder order,
) {
  final steps = [
    _first((option) => option.isAvailable),
    _first((option) => !option.isClosed && !option.closesTooEarly),
    if (order == .cheapest) _byPrice,
    _byDistance,
    // Keeps the order the same after every refresh.
    (ParkingOption a, ParkingOption b) => a.carPark.id - b.carPark.id,
  ];
  return options.toList()..sort((a, b) {
    return steps
        .map((compare) => compare(a, b))
        .firstWhere((result) => result != 0, orElse: () => 0);
  });
}

Comparator<ParkingOption> _first(bool Function(ParkingOption option) isTrue) {
  return (a, b) => (isTrue(b) ? 1 : 0) - (isTrue(a) ? 1 : 0);
}

int _byPrice(ParkingOption a, ParkingOption b) {
  return switch ((a.kurus, b.kurus)) {
    (final int a, final int b) => a.compareTo(b),
    (null, null) => 0,
    (null, _) => 1,
    (_, null) => -1,
  };
}

int _byDistance(ParkingOption a, ParkingOption b) {
  return (a.meters ?? 0).compareTo(b.meters ?? 0);
}
