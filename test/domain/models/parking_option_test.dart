import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/opening_hours.dart';

import '../../helpers/car_parks.dart';

void main() {
  ParkingOption evaluate({
    CarPark? carPark,
    CarParkDetail? detail,
    Duration stay = const Duration(hours: 1),
  }) {
    return ParkingOption.evaluate(
      carPark: carPark ?? testCarPark(),
      detail: detail,
      destination: const GeoPoint(41.01, 29),
      // 12:00 in Istanbul.
      arrival: DateTime.utc(2026, 6, 15, 9),
      stay: stay,
    );
  }

  group('ParkingOption.evaluate', () {
    test('combines price, distance, free spaces and opening hours', () {
      final carPark = testCarPark(
        workHours: '08:00-12:30',
        listedFreeSpaces: 12,
      );
      final detail = testCarParkDetail();

      final option = evaluate(carPark: carPark, detail: detail);

      expect(option.carPark, carPark);
      expect(option.detail, detail);
      expect(option.kurus, 11000);
      expect(option.meters, closeTo(1112, 1));
      expect(option.freeSpaces, 12);
      expect(option.openingStatus, OpeningStatus.closesDuringStay);
      expect(option.isAvailable, isTrue);
    });

    test('is free within the free minutes', () {
      final option = evaluate(
        carPark: testCarPark(freeMinutes: 60),
        detail: testCarParkDetail(),
      );

      expect(option.kurus, 0);
    });

    test('has an unknown price without a car tariff', () {
      final option = evaluate(
        carPark: testCarPark(freeMinutes: 60),
        detail: testCarParkDetail(tariff: 'Tam Gün Otobüs : 100,00'),
      );

      expect(option.kurus, isNull);
    });

    test('is not available when full', () {
      final option = evaluate(
        carPark: testCarPark(listedFreeSpaces: 0),
        detail: testCarParkDetail(),
      );

      expect(option.isFull, isTrue);
      expect(option.isAvailable, isFalse);
    });

    test('is not available when closed on arrival', () {
      final option = evaluate(
        carPark: testCarPark(workHours: '13:00-07:00'),
        detail: testCarParkDetail(),
      );

      expect(option.isClosed, isTrue);
      expect(option.isAvailable, isFalse);
    });

    test('does not trust 1 free space, which can mean "no data"', () {
      final carPark = testCarPark(listedFreeSpaces: 1);
      final options = [
        evaluate(carPark: carPark),
        evaluate(
          carPark: carPark,
          detail: testCarParkDetail(freeSpaces: null),
        ),
      ];

      for (final option in options) {
        expect(option.freeSpaces, isNull);
        expect(option.isFull, isFalse);
        expect(option.isAvailable, isTrue);
      }
    });

    test('trusts 1 free space if the car park has been measured', () {
      final option = evaluate(
        carPark: testCarPark(listedFreeSpaces: 1),
        detail: testCarParkDetail(),
      );

      expect(option.freeSpaces, 1);
    });

    test('has an unknown price without a detail', () {
      final option = evaluate(carPark: testCarPark(listedFreeSpaces: 25));

      expect(option.kurus, isNull);
      expect(option.freeSpaces, 25);
    });

    test('is available when the opening hours cannot be read', () {
      final option = evaluate(
        carPark: testCarPark(workHours: 'Hafta içi'),
        detail: testCarParkDetail(),
      );

      expect(option.openingStatus, isNull);
      expect(option.isAvailable, isTrue);
    });
  });
}
