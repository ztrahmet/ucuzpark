import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

import '../../helpers/car_parks.dart';

void main() {
  const point = GeoPoint(41, 29);
  final place = CurrentLocation(point, foundAt: testTime);

  test('CurrentLocation is looked for again before it is outdated', () {
    DateTime after(int minutes) => testTime.add(Duration(minutes: minutes));

    expect(place.needsRenewal(now: after(10)), isFalse);
    expect(place.needsRenewal(now: after(11)), isTrue);
    expect(place.isOutdated(now: after(15)), isFalse);
    expect(place.isOutdated(now: after(16)), isTrue);
    // The clock of the phone was set back.
    expect(place.isOutdated(now: after(-16)), isTrue);
  });

  test('CurrentLocation only follows the phone when that has really moved', () {
    CurrentLocation found(double meters) => CurrentLocation(
      point.moved(north: meters),
      foundAt: testTime.add(const Duration(minutes: 11)),
      isApproximate: true,
    );

    final near = place.renewed(found(190));
    expect(near.location, point);
    expect(near.foundAt, found(190).foundAt);
    expect(near.isApproximate, isTrue);

    expect(place.renewed(found(210)), found(210));
  });
}
