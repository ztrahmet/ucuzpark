import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fixtures.dart';

void main() {
  const center = GeoPoint(41, 29);
  // About 111 m, 556 m and 1112 m away.
  final near = testCarPark(id: 1, location: const GeoPoint(41.001, 29));
  final middle = testCarPark(id: 2, location: const GeoPoint(41.005, 29));
  final far = testCarPark(id: 3, location: const GeoPoint(41.01, 29));

  CityParking cityWith(List<ListedCarPark> list) {
    return const CityParking.unknown().withList((
      data: list,
      loadedAt: testTime,
    ));
  }

  final city = cityWith([
    for (final carPark in [far, middle, near])
      (carPark: carPark, freeSpaces: 40),
  ]);

  group('CityParking', () {
    test('knows nothing before the first list', () {
      expect(const CityParking.unknown().listedAt, isNull);
      expect(const CityParking.unknown().carParks, isEmpty);
    });

    test('forgets car parks that are no longer in the list', () {
      final later = testTime.add(const Duration(hours: 1));
      final updated = city
          .withDetail(1, (data: testDetail(), loadedAt: testTime))
          .withList((data: [(carPark: near, freeSpaces: 3)], loadedAt: later));

      expect(updated.listedAt, later);
      expect(updated[2], isNull);
      expect(updated[1]?.detail, isNotNull);
      expect(updated[1]?.freeSpaces?.count, 3);
    });

    test('ignores the detail of a car park that is not in the list', () {
      final answer = (data: testDetail(), loadedAt: testTime);

      expect(city.withDetail(99, answer), city);
    });
  });

  group('CityParking.near', () {
    List<int> idsNear(int radius, {CityParking? among}) => [
      for (final known in (among ?? city).near(center, radiusInMeters: radius))
        known.carPark.id,
    ];

    test('finds car parks within the radius, nearest first', () {
      expect(idsNear(1000), [1, 2]);
    });

    test('finds only the nearest when none is within the radius', () {
      expect(idsNear(100), [1]);
    });

    test('finds nothing in an empty city', () {
      expect(idsNear(1000, among: cityWith([])), isEmpty);
    });

    test('does not limit how many car parks it finds', () {
      final real = cityWith(parseCarParks(readFixture('ispark/list')));
      const sultanahmet = GeoPoint(41.0082, 28.9784);

      expect(
        real.near(sultanahmet, radiusInMeters: 2000).length,
        greaterThan(15),
      );
    });
  });
}
