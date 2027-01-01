import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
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
  }) {
    return ParkingOption.evaluate(
      KnownCarPark(
        carPark: carPark ?? testCarPark(),
        listedAt: testTime,
        detail: detail == null ? null : (data: detail, loadedAt: testTime),
        freeSpaces: freeSpaces,
      ),
      ParkingSearch(
        destination: const MapPoint(GeoPoint(41.01, 29)),
        visit: Visit(stay: const Duration(hours: 1), arrival: arrival),
        radiusInMeters: 2000,
      ),
      now: testTime,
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

    test('is free within the free minutes', () {
      final option = evaluate(
        carPark: testCarPark(freeMinutes: 60),
        detail: testDetail().detail,
      );

      expect(option.kurus, 0);
    });

    test('has an unknown price without a car tariff', () {
      final option = evaluate(
        carPark: testCarPark(freeMinutes: 60),
        detail: testDetail(tariff: 'Tam Gün Otobüs : 100,00').detail,
      );

      expect(option.kurus, isNull);
    });

    test('is not available when full', () {
      final option = evaluate(freeSpaces: free(0));

      expect(option.isFull, isTrue);
      expect(option.isAvailable, isFalse);
    });

    test('may be available when it was full a while ago', () {
      final option = evaluate(
        freeSpaces: free(0, age: const Duration(minutes: 31)),
      );

      expect(option.isFull, isTrue);
      expect(option.areFreeSpacesOutdated, isTrue);
      expect(option.isAvailable, isTrue);
    });

    test('is available when the free spaces are unknown', () {
      final option = evaluate();

      expect(option.isFull, isFalse);
      expect(option.areFreeSpacesOutdated, isFalse);
      expect(option.isAvailable, isTrue);
    });

    test('is not available when closed on arrival', () {
      final option = evaluate(
        carPark: testCarPark(workHours: '13:00-07:00'),
        detail: testDetail().detail,
      );

      expect(option.isClosed, isTrue);
      expect(option.isAvailable, isFalse);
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

    test('has an unknown price without a detail', () {
      expect(evaluate(freeSpaces: free(25)).kurus, isNull);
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
        expect(option.fitsStay, isTrue);
        expect(option.kurus, isNull);
      });

      test('lets the car stay when its hours end', () {
        final option = onStreet('08:00-12:30');

        expect(option.openingStatus, OpeningStatus.closesDuringStay);
        expect(option.fitsStay, isTrue);
        expect(option.kurus, 11000);
      });
    });

    test('is available when the opening hours cannot be read', () {
      final option = evaluate(
        carPark: testCarPark(workHours: 'Hafta içi'),
        detail: testDetail().detail,
      );

      expect(option.openingStatus, isNull);
      expect(option.isAvailable, isTrue);
    });
  });
}
