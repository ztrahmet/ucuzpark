import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

import '../helpers/car_parks.dart';

void main() {
  test('findParkingOptions judges and ranks the car parks nearby', () {
    KnownCarPark known(int id, GeoPoint location, String tariff) {
      return KnownCarPark(
        carPark: testCarPark(id: id, location: location),
        listedAt: testTime,
        detail: (data: testDetail(tariff: tariff).detail, loadedAt: testTime),
      );
    }

    final city = CityParking({
      1: known(1, const GeoPoint(41, 29), 'Tam Gün : 150,00'),
      2: known(2, const GeoPoint(41.005, 29), 'Tam Gün : 90,00'),
      3: known(3, const GeoPoint(41.01, 29), 'Tam Gün : 10,00'),
    }, listedAt: testTime);

    final options = findParkingOptions(city, testSearch, now: testTime);

    expect(options.map((option) => option.carPark.id), [2, 1]);
  });

  group('rankParkingOptions', () {
    ParkingOption option(
      int id, {
      required int? lira,
      double meters = 100,
      OpeningStatus? openingStatus = OpeningStatus.open,
    }) {
      return testOption(
        id: id,
        openingStatus: openingStatus,
        kurus: lira == null ? null : lira * 100,
        meters: meters,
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

    test('puts car parks last that are not open for the whole stay', () {
      expect(
        rankedIds([
          option(1, lira: 10, openingStatus: OpeningStatus.closesDuringStay),
          option(2, lira: 5, openingStatus: OpeningStatus.closed),
          option(3, lira: null),
          option(4, lira: 600),
          option(5, lira: 500, openingStatus: null),
        ]),
        [5, 4, 3, 2, 1],
      );
    });

    test('keeps a fixed order when price and distance are equal', () {
      expect(rankedIds([option(2, lira: 110), option(1, lira: 110)]), [1, 2]);
    });

    test('does not change the list it gets', () {
      final options = [option(1, lira: 140), option(2, lira: 90)];
      rankParkingOptions(options);

      expect(options.first.carPark.id, 1);
    });
  });
}
