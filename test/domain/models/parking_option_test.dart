import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';

import '../../helpers/car_parks.dart';

void main() {
  FreeSpaces free(int count, {Duration age = Duration.zero}) {
    return FreeSpaces(count, measuredAt: testTime.subtract(age));
  }

  ParkingOption evaluate({
    CarPark? carPark,
    CarParkDetail? detail,
    FreeSpaces? freeSpaces,
    DateTime? arrival,
    Duration stay = const Duration(hours: 1),
    bool usesParkAndRide = false,
  }) {
    return ParkingOption.evaluate(
      KnownCarPark(
        carPark: carPark ?? testCarPark(),
        listedAt: testTime,
        detail: detail == null ? null : (data: detail, loadedAt: testTime),
        freeSpaces: freeSpaces,
      ),
      Visit(stay: stay, arrival: arrival),
      now: testTime,
      destination: const GeoPoint(41.01, 29),
      usesParkAndRide: usesParkAndRide,
    );
  }

  group('ParkingOption.evaluate', () {
    test('combines price, distance, free spaces and opening hours', () {
      final carPark = testCarPark(workHours: '08:00-12:30');
      final detail = testDetail().detail;

      final option = evaluate(
        carPark: carPark,
        detail: detail,
        freeSpaces: free(12),
      );

      expect(option.carPark, carPark);
      expect(option.detail, detail);
      expect(option.kurus, 11000);
      expect(option.meters, closeTo(1112, 1));
      expect(option.freeSpaces, free(12));
      expect(option.openingStatus, OpeningStatus.closesDuringStay);
      expect(option.isAvailable, isTrue);
    });

    test('accepts a car park that is only closed in between', () {
      ParkingOption overnight(Duration stay) => evaluate(
        carPark: testCarPark(workHours: '08:00-23:00'),
        detail: testDetail().detail,
        stay: stay,
      );

      // From 12:00.
      final back = overnight(const Duration(hours: 20));
      expect(back.isClosedInBetween, isTrue);
      expect(back.closesTooEarly, isFalse);
      expect(back.isGoodMatch, isTrue);
      expect(back.longestStay, const Duration(hours: 24));

      final tooSoon = overnight(const Duration(hours: 19));
      expect(tooSoon.isClosedInBetween, isFalse);
      expect(tooSoon.closesTooEarly, isTrue);
      expect(tooSoon.isGoodMatch, isFalse);
    });

    test('knows up to which stay the price is the same', () {
      Duration? longestStay(String tariff, {String workHours = '24 Saat'}) {
        return evaluate(
          carPark: testCarPark(workHours: workHours),
          detail: testDetail(tariff: tariff).detail,
        ).longestStay;
      }

      const upTo4Hours = '0-4 Saat : 90,00;Tam Gün : 200,00';
      expect(longestStay(upTo4Hours), const Duration(hours: 4));
      expect(longestStay('0-1 Saat : 90,00;Tam Gün : 200,00'), isNull);
      expect(longestStay(''), isNull);
      // It is 12:00, so nobody can stay for 4 hours here.
      expect(longestStay(upTo4Hours, workHours: '08:00-15:00'), isNull);
      expect(longestStay(upTo4Hours, workHours: '?'), isNotNull);
    });

    test('has an unknown price without a price for cars', () {
      final onlyBuses = testDetail(
        tariff: 'Tam Gün Otobüs : 100,00',
        freeMinutes: 60,
      ).detail;
      expect(evaluate(detail: onlyBuses).kurus, isNull);
      expect(evaluate().kurus, isNull);
    });

    test('is available unless it is surely full or closed', () {
      const old = Duration(minutes: 31);
      expect(evaluate(freeSpaces: free(0)).isAvailable, isFalse);
      expect(evaluate(freeSpaces: free(0, age: old)).isAvailable, isTrue);
      expect(evaluate().isAvailable, isTrue);

      // It is 12:00 now.
      bool isAvailable(String workHours) =>
          evaluate(carPark: testCarPark(workHours: workHours)).isAvailable;
      expect(isAvailable('13:00-07:00'), isFalse);
      expect(isAvailable('Hafta içi'), isTrue);
    });

    test('is judged for the planned arrival', () {
      final option = evaluate(
        // It is 12:00 now.
        carPark: testCarPark(workHours: '14:00-18:00'),
        freeSpaces: free(0),
        arrival: testTime.add(const Duration(hours: 3)),
      );

      expect(option.openingStatus, OpeningStatus.open);
      // Nobody knows how many spaces will be free then.
      expect(option.areFreeSpacesOutdated, isTrue);
      expect(option.isAvailable, isTrue);
    });

    test('knows when the free spaces on arrival are unknown', () {
      bool isLater(int minutes) =>
          evaluate(arrival: testTime.add(Duration(minutes: minutes))).isLater;

      expect(evaluate().isLater, isFalse);
      expect(isLater(30), isFalse);
      expect(isLater(31), isTrue);
    });

    test('warns when only few spaces are left', () {
      bool hasFew(int count, {int capacity = 1000, Duration? age}) => evaluate(
        carPark: testCarPark(capacity: capacity),
        freeSpaces: free(count, age: age ?? Duration.zero),
      ).hasFewSpaces;

      expect(hasFew(0), isFalse);
      expect(hasFew(49), isTrue);
      expect(hasFew(50), isFalse);
      expect(hasFew(5, capacity: 10), isTrue);
      expect(hasFew(6, capacity: 10), isFalse);
      expect(hasFew(5, age: const Duration(hours: 1)), isFalse);
    });

    test('knows how close to closing time the user leaves', () {
      // It is 12:00, and the car park closes at 18:00.
      ParkingOption leavingAfter(Duration stay, {CarParkType? type}) =>
          evaluate(
            carPark: testCarPark(
              workHours: '08:00-18:00',
              type: type ?? CarParkType.covered,
            ),
            stay: stay,
          );

      final early = leavingAfter(const Duration(hours: 4, minutes: 59));
      expect(early.closesSoonAfter, isFalse);
      expect(early.closesTooEarly, isFalse);

      final tight = leavingAfter(const Duration(hours: 5));
      expect(tight.closesSoonAfter, isTrue);
      expect(tight.openAfterLeaving, const Duration(hours: 1));

      final last = leavingAfter(const Duration(hours: 6));
      expect(last.openAfterLeaving, Duration.zero);
      expect(last.closesTooEarly, isFalse);

      final late = leavingAfter(const Duration(hours: 6, minutes: 1));
      expect(late.closesTooEarly, isTrue);
      expect(late.closesSoonAfter, isFalse);
      expect(late.isAvailable, isTrue);
      expect(late.isGoodMatch, isFalse);

      // There is no gate that could lock the car in.
      const street = CarParkType.onStreet;
      expect(
        leavingAfter(const Duration(hours: 5), type: street).closesSoonAfter,
        isFalse,
      );
      expect(evaluate().closesSoonAfter, isFalse);
    });

    test('shows what each length of stay costs', () {
      final option = evaluate(
        detail: testDetail(
          tariff: '0-1 Saat : 90,00;1-2 Saat : 90,00;Tam Gün : 200,00',
          freeMinutes: 15,
        ).detail,
      );

      expect(
        [for (final step in option.priceSteps) (step.maxMinutes, step.kurus)],
        [(15, 0), (120, 9000), (1440, 20000)],
      );
    });

    test('halves prices for users of Park and Ride', () {
      ParkingOption at(int id, {required bool usesParkAndRide}) => evaluate(
        carPark: testCarPark(id: id),
        detail: testDetail().detail,
        usesParkAndRide: usesParkAndRide,
      );

      final vatan = at(1487, usesParkAndRide: true);
      expect((vatan.kurus, vatan.normalKurus), (5500, 11000));
      expect(vatan.priceSteps.last.kurus, 18500);

      final others = at(1487, usesParkAndRide: false);
      expect(others.hasParkAndRide, isTrue);
      expect(others.kurus, 11000);

      final elsewhere = at(7, usesParkAndRide: true);
      expect(elsewhere.hasParkAndRide, isFalse);
      expect(elsewhere.kurus, 11000);
    });

    group('on the street', () {
      ParkingOption onStreet(String workHours) => evaluate(
        carPark: testCarPark(workHours: workHours, type: CarParkType.onStreet),
        detail: testDetail().detail,
      );

      test('is not closed outside its hours, but has no known price', () {
        final option = onStreet('13:00-18:00');

        expect(option.isClosed, isFalse);
        expect(option.isAvailable, isTrue);
        expect(option.closesTooEarly, isFalse);
        expect(option.kurus, isNull);
      });

      test('lets the car stay when its hours end', () {
        final option = onStreet('08:00-12:30');

        expect(option.openingStatus, OpeningStatus.closesDuringStay);
        expect(option.closesTooEarly, isFalse);
        expect(option.kurus, 11000);
      });
    });
  });
}
