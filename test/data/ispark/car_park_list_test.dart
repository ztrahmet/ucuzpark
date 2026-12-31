import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

import '../../helpers/fixtures.dart';

void main() {
  Map<String, dynamic> record([Map<String, dynamic> changes = const {}]) {
    return {
      'parkID': 7,
      'parkName': 'Test Otoparkı',
      'lat': '41.0246',
      'lng': '29.0915',
      'capacity': 100,
      'emptyCapacity': 40,
      'workHours': '24 Saat',
      'parkType': 'AÇIK OTOPARK',
      'freeTime': 15,
      'district': 'ÜMRANİYE',
      'isOpen': 0,
      ...changes,
    };
  }

  group('parseCarParks', () {
    test('reads every record of the real list', () {
      final carParks = parseCarParks(readFixture('ispark/list'));

      expect(carParks, hasLength(229));
      expect(
        carParks.first,
        const CarPark(
          id: 3068,
          name: '15 Temmuz Şehitler Meydanı Zeminaltı Otoparkı',
          district: 'ÜMRANİYE',
          location: GeoPoint(41.0246, 29.0915),
          type: CarParkType.covered,
          capacity: 1029,
          listedFreeSpaces: 577,
          workHours: '24 Saat',
          freeMinutes: 15,
        ),
      );
    });

    test('knows every car park type in the real list', () {
      final types = parseCarParks(readFixture('ispark/list'))
          .map((carPark) => carPark.type)
          .toSet();

      expect(types, {
        CarParkType.openAir,
        CarParkType.covered,
        CarParkType.onStreet,
      });
    });

    test('accepts a car park type it does not know', () {
      final carParks = parseCarParks([
        record({'parkType': 'KATLI OTOPARK'}),
      ]);

      expect(carParks.single.type, CarParkType.other);
    });

    final brokenRecords = <String, Object?>{
      'is not an object': 'text',
      'is null': null,
      'has no name': record()..remove('parkName'),
      'has null opening hours': record({'workHours': null}),
      'has text as capacity': record({'capacity': 'many'}),
      // How Dart reads a JSON number such as 1e999.
      'has an infinite capacity': record({'capacity': double.infinity}),
      'has an empty latitude': record({'lat': ''}),
      'has a longitude that is not a number': record({'lng': 'NaN'}),
      'has id 0': record({'parkID': 0}),
    };
    for (final MapEntry(key: problem, value: broken) in brokenRecords.entries) {
      test('leaves out a record that $problem', () {
        final carParks = parseCarParks([broken, record()]);

        expect(carParks.map((carPark) => carPark.id), [7]);
      });
    }

    test('returns a repeated car park only once', () {
      final carParks = parseCarParks([
        record(),
        record({'parkID': 8}),
        record(),
      ]);

      expect(carParks.map((carPark) => carPark.id), [7, 8]);
    });

    test('accepts an empty list', () {
      expect(parseCarParks(<Object?>[]), isEmpty);
    });

    test('fails when no record can be read', () {
      expect(
        () => parseCarParks([
          {'id': 1},
        ]),
        throwsFormatException,
      );
    });

    test('fails when the response is not a list', () {
      expect(() => parseCarParks('<html>Bakım</html>'), throwsFormatException);
      expect(() => parseCarParks(null), throwsFormatException);
    });
  });
}
