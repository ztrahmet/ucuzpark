import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

import '../helpers/car_parks.dart';
import '../helpers/fixtures.dart';

void main() {
  group('carParksNear', () {
    const center = GeoPoint(41, 29);
    // About 111 m, 556 m and 1112 m away.
    final near = testCarPark(id: 1, location: const GeoPoint(41.001, 29));
    final middle = testCarPark(id: 2, location: const GeoPoint(41.005, 29));
    final far = testCarPark(id: 3, location: const GeoPoint(41.01, 29));

    test('keeps car parks within the radius, nearest first', () {
      expect(
        carParksNear(center, [far, middle, near], radiusInMeters: 1000),
        [near, middle],
      );
    });

    test('is empty when nothing is near', () {
      expect(carParksNear(center, [far], radiusInMeters: 500), isEmpty);
    });

    test('does not limit how many car parks it returns', () {
      final carParks = parseCarParks(readFixture('ispark/list'));
      final around = carParksNear(
        const GeoPoint(41.0082, 28.9784),
        carParks,
        radiusInMeters: 2000,
      );

      expect(around.length, greaterThan(15));
    });
  });

  group('rankParkingOptions', () {
    ParkingOption option(int id, {required int? lira, double meters = 100}) {
      return ParkingOption(
        carPark: testCarPark(id: id),
        detail: null,
        kurus: lira == null ? null : lira * 100,
        meters: meters,
        freeSpaces: 10,
        freeSpacesAt: testTime,
        areFreeSpacesOutdated: false,
        openingStatus: OpeningStatus.open,
      );
    }

    List<int> rankedIds(List<ParkingOption> options) {
      return [
        for (final option in rankParkingOptions(options)) option.carPark.id,
      ];
    }

    test('puts the cheapest first, even if it is farther away', () {
      expect(
        rankedIds([
          option(1, lira: 140, meters: 50),
          option(2, lira: 90, meters: 900),
          option(3, lira: 0, meters: 950),
        ]),
        [3, 2, 1],
      );
    });

    test('puts the nearest first when prices are equal', () {
      expect(
        rankedIds([
          option(1, lira: 110, meters: 300),
          option(2, lira: 110, meters: 200),
        ]),
        [2, 1],
      );
    });

    test('puts unknown prices last, nearest first', () {
      expect(
        rankedIds([
          option(1, lira: null, meters: 20),
          option(2, lira: null, meters: 10),
          option(3, lira: 600, meters: 900),
        ]),
        [3, 2, 1],
      );
    });

    test('keeps a fixed order when price and distance are equal', () {
      expect(
        rankedIds([option(2, lira: 110), option(1, lira: 110)]),
        [1, 2],
      );
    });

    test('does not change the list it gets', () {
      final options = [option(1, lira: 140), option(2, lira: 90)];
      rankParkingOptions(options);

      expect(options.first.carPark.id, 1);
    });
  });
}
