import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

void main() {
  test('GeoPoint.metersTo measures in every direction', () {
    const start = GeoPoint(41, 29);

    // One degree of latitude is 111,195 m. A degree of longitude is shorter by
    // the cosine of the latitude.
    expect(start.metersTo(const GeoPoint(41.01, 29)), closeTo(1112, 1));
    expect(start.metersTo(const GeoPoint(41, 29.01)), closeTo(839.2, 1));
  });

  test('GeoPoint.moved goes the given distance', () {
    const start = GeoPoint(41, 29);
    final north = start.moved(north: 1000);
    final west = start.moved(east: -500);

    expect(start.metersTo(north), closeTo(1000, 1));
    expect(north.latitude, greaterThan(start.latitude));
    expect(start.metersTo(west), closeTo(500, 1));
    expect(west.longitude, lessThan(start.longitude));
  });
}
