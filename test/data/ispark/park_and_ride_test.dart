import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/data/ispark/park_and_ride_parser.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/park_and_ride.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fixtures.dart';

void main() {
  group('parseParkAndRide', () {
    final list = parseParkAndRide(readFixture('ispark/park_and_ride'));

    test('reads every car park of the real list', () {
      expect(list, hasLength(23));
      for (final (:carPark, freeSpaces: _) in list) {
        expect(carPark.openingHours, isNotNull, reason: carPark.name);
        expect(ParkAndRideId.isOne(carPark.id), isTrue);
      }
    });

    test('writes type and hours like the normal service', () {
      final vatan = list.first.carPark;
      expect(vatan.type, CarParkType.openAir);
      expect(vatan.workHours, '24 Saat');
      expect(
        list.map((listed) => listed.carPark.workHours),
        contains('06:00-22:00'),
      );
    });

    test('leaves out broken records, and fails without a list', () {
      final areas =
          ((readFixture('ispark/park_and_ride')! as Map)['result']
                  as Map)['areas']
              as List;
      final json = {
        'result': {
          'areas': [
            null,
            {...areas.first as Map<String, dynamic>, 'latitude': 'north'},
            areas.last,
          ],
        },
      };
      expect(parseParkAndRide(json), [list.last]);

      expect(
        () => parseParkAndRide({'result': <String, Object>{}}),
        throwsFormatException,
      );
    });
  });

  group('parseParkAndRideDetail', () {
    test('writes the prices for cars like the normal service', () {
      final answer = parseParkAndRideDetail(
        readFixture('ispark/park_and_ride_1512'),
        now: testTime,
      )!;

      expect(
        answer.detail.tariff,
        [
          '0-1 Saat : 140,00',
          '1-2 Saat : 180,00',
          '2-4 Saat : 230,00',
          '4-8 Saat : 290,00',
          '8-12 Saat : 370,00',
          'Tam Gün : 450,00',
        ].join(';'),
      );
      expect(answer.detail.freeMinutes, 15);
      expect(answer.detail.monthlyLira, 5500);
      expect(answer.freeSpaces, FreeSpaces(681, measuredAt: testTime));
    });

    test('writes only real prices for cars, sorted and also in minutes', () {
      Map<String, Object> price(num minutes, num lira, [String? vehicle]) => {
        'vehicle_type_id': {'name': vehicle ?? 'Otomobil'},
        'time': minutes,
        'rate': lira,
      };
      final answer = parseParkAndRideDetail({
        'result': {
          'objects': [
            {
              'base_price': 0,
              'unpaid_duration': 0,
              'available_capacity': 1,
              'tariffs': [
                price(1440, 450.5),
                price(120, 90),
                price(30, 40),
                price(60, 0),
                price(60, 10, 'Motosiklet'),
              ],
            },
          ],
        },
      }, now: testTime)!;

      expect(
        answer.detail.tariff,
        '0-30 Dk : 40,00;30-120 Dk : 90,00;Tam Gün : 450,50',
      );
      expect(
        parseTariff(answer.detail.tariff)
            .priceFor(const Duration(hours: 1), freeMinutes: 0)
            ?.kurus,
        9000,
      );
    });

    test('has no monthly price when it is 0', () {
      final answer = parseParkAndRideDetail(
        readFixture('ispark/park_and_ride_1501'),
        now: testTime,
      )!;

      expect(answer.detail.monthlyLira, isNull);
    });

    test('returns null when there is no such car park', () {
      final json = {
        'result': {'objects': <Object>[]},
      };
      expect(parseParkAndRideDetail(json, now: testTime), isNull);
    });
  });

  test('ParkAndRide is offered at 21 real car parks until the end of 2027', () {
    final names = {
      for (final (:carPark, freeSpaces: _) in parseParkAndRide(
        readFixture('ispark/park_and_ride'),
      ))
        carPark.name,
    };
    final offered = [
      ...parseCarParks(readFixture('ispark/list')),
      ...parseParkAndRide(readFixture('ispark/park_and_ride')),
    ].where((car) => ParkAndRide.isOffered(car.carPark.id, time: testTime));

    expect(offered, hasLength(21));
    expect(names, containsAll(offered.map((listed) => listed.carPark.name)));
    final end = DateTime.utc(2027, 12, 31, 21);
    final id = offered.first.carPark.id;
    expect(
      ParkAndRide.isOffered(id, time: end.subtract(const Duration(minutes: 1))),
      isTrue,
    );
    expect(ParkAndRide.isOffered(id, time: end), isFalse);
  });
}
