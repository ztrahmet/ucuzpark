import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

import '../helpers/fixtures.dart';

void main() {
  group('Istanbul', () {
    test('contains every car park, and its own center', () {
      final carParks = parseCarParks(readFixture('ispark/list'));

      expect(
        carParks.where((listed) => !Istanbul.contains(listed.carPark.location)),
        isEmpty,
      );
      expect(Istanbul.contains(Istanbul.center), isTrue);
    });

    test('does not contain other places', () {
      for (final point in const [
        GeoPoint(39.93, 32.85),
        GeoPoint(41, 27.9),
        GeoPoint(41, 30),
        GeoPoint(40.7, 29),
        GeoPoint(41.7, 29),
        GeoPoint(double.nan, 29),
        GeoPoint(41, double.nan),
      ]) {
        expect(Istanbul.contains(point), isFalse, reason: '$point');
      }
    });
  });
}
