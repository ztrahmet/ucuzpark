import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/parking_ranking.dart';

import '../helpers/car_parks.dart';

void main() {
  /// A car park this many meters north of the destination. It is closed from
  /// 11:00 on if it [isClosed], and now it is 12:00.
  KnownCarPark known(
    int id, {
    required int meters,
    int? lira = 100,
    String? tariff,
    bool isClosed = false,
    String? workHours,
  }) {
    final carPark = KnownCarPark(
      carPark: testCarPark(
        id: id,
        location: GeoPoint(41 + meters / 111195, 29),
        workHours: workHours ?? (isClosed ? '08:00-11:00' : '24 Saat'),
      ),
      listedAt: testTime,
    );
    if (lira == null && tariff == null) return carPark;
    return carPark.withDetail((
      data: testDetail(tariff: tariff ?? 'Tam Gün : $lira,00'),
      loadedAt: testTime,
    ));
  }

  CityParking cityOf(List<KnownCarPark> carParks) => CityParking({
    for (final known in carParks) known.carPark.id: known,
  }, listedAt: testTime);

  group('findParkingOptions', () {
    List<int> foundIds(List<KnownCarPark> carParks) => [
      for (final option in findParkingOptions(
        cityOf(carParks),
        testSearch,
        now: testTime,
      ))
        option.carPark.id,
    ];

    test('judges and ranks the car parks within the radius', () {
      expect(
        foundIds([
          known(1, meters: 0, lira: 150),
          known(2, meters: 999, lira: 90),
          known(3, meters: 1001, lira: 10),
        ]),
        [2, 1],
      );
    });

    test('adds the nearest good one when none is within the radius', () {
      expect(
        foundIds([
          known(1, meters: 3000),
          known(2, meters: 1500, isClosed: true),
          known(3, meters: 2000),
        ]),
        [3],
      );
    });

    test('adds the nearest good one when the others are no good match', () {
      expect(
        foundIds([
          known(1, meters: 100, isClosed: true),
          // Closes before the stay of 3 hours ends.
          known(2, meters: 200, workHours: '08:00-14:00'),
          known(3, meters: 300, tariff: 'Tam Gün Otobüs : 50,00'),
          known(4, meters: 2500),
          known(5, meters: 2600, lira: 10),
        ]),
        [4, 3, 2, 1],
      );
    });

    test('adds none while a near one could still be good', () {
      expect(
        foundIds([known(1, meters: 300, lira: null), known(2, meters: 2500)]),
        [1],
      );
    });

    test('shows at least the nearest when no good one is known', () {
      final closed = known(1, meters: 2000, isClosed: true);
      expect(foundIds([known(2, meters: 2100, isClosed: true), closed]), [1]);
      expect(foundIds([]), isEmpty);
    });
  });

  group('findMissingDetails', () {
    List<int> missingIds(List<KnownCarPark> carParks) => [
      for (final known in findMissingDetails(
        cityOf(carParks),
        testSearch,
        now: testTime,
      ))
        known.carPark.id,
    ];

    test('are those within the radius first', () {
      expect(
        missingIds([
          known(1, meters: 100, lira: null),
          known(2, meters: 200),
          known(3, meters: 300, lira: null),
          known(4, meters: 2000, lira: null),
        ]),
        [1, 3],
      );
    });

    test('is the next one that could be good when there is no good one', () {
      expect(
        missingIds([
          known(1, meters: 100, isClosed: true),
          known(2, meters: 2000, lira: null, isClosed: true),
          known(3, meters: 2500, lira: null),
          known(4, meters: 2600, lira: null),
        ]),
        [3],
      );
    });

    test('is empty once a good one is known', () {
      expect(missingIds([known(1, meters: 100)]), isEmpty);
      expect(
        missingIds([
          known(1, meters: 2000),
          known(2, meters: 3000, lira: null),
        ]),
        isEmpty,
      );
    });
  });

  group('rankParkingOptions', () {
    ParkingOption option(
      int id, {
      required int? lira,
      double meters = 100,
      OpeningStatus? openingStatus = OpeningStatus.open,
      CarParkType type = CarParkType.openAir,
      int? freeSpaces = 40,
    }) {
      return testOption(
        id: id,
        openingStatus: openingStatus,
        kurus: lira == null ? null : lira * 100,
        meters: meters,
        type: type,
        freeSpaces: freeSpaces,
      );
    }

    List<int> rankedIds(
      List<ParkingOption> options, {
      ResultOrder order = ResultOrder.cheapest,
    }) => [
      for (final option in rankParkingOptions(options, order))
        option.carPark.id,
    ];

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

    test('puts unknown prices after known ones, nearest first', () {
      expect(
        rankedIds([
          option(1, lira: null, meters: 20),
          option(2, lira: null, meters: 10),
          option(3, lira: 600, meters: 900),
        ]),
        [3, 2, 1],
      );
    });

    test('puts last what locks the car in, and then what nobody can use', () {
      const early = OpeningStatus.closesDuringStay;
      final options = [
        option(1, lira: 10, meters: 10, openingStatus: OpeningStatus.closed),
        option(2, lira: 20, meters: 20, freeSpaces: 0),
        option(3, lira: 30, meters: 30, openingStatus: early),
        option(4, lira: null, meters: 40),
        option(5, lira: 500, meters: 50, openingStatus: null),
      ];

      expect(rankedIds(options), [5, 4, 3, 2, 1]);
      expect(rankedIds(options, order: ResultOrder.nearest), [4, 5, 3, 2, 1]);
    });

    test('does not mind when the hours of on-street parking end', () {
      expect(
        rankedIds([
          option(1, lira: 50),
          option(
            2,
            lira: 40,
            openingStatus: OpeningStatus.closesDuringStay,
            type: CarParkType.onStreet,
          ),
        ]),
        [2, 1],
      );
    });

    test('can put the nearest first', () {
      expect(
        rankedIds([
          option(1, lira: 10, meters: 300),
          option(2, lira: 90, meters: 200),
          option(3, lira: null, meters: 100),
        ], order: ResultOrder.nearest),
        [3, 2, 1],
      );
    });

    test('keeps a fixed order when price and distance are equal', () {
      final (one, two) = (option(1, lira: 110), option(2, lira: 110));
      expect(rankedIds([one, two]), [1, 2]);
      expect(rankedIds([two, one]), [1, 2]);
    });
  });
}
