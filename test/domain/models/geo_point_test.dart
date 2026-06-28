import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

void main() {
  group('GeoPoint.metersTo', () {
    const start = GeoPoint(41, 29);

    test('is 0 for the same point', () {
      expect(start.metersTo(start), 0);
    });

    test('measures north-south and east-west distances', () {
      // One degree of latitude is 111,195 m. A degree of longitude is shorter
      // by the cosine of the latitude.
      expect(start.metersTo(const GeoPoint(41.01, 29)), closeTo(1112, 1));
      expect(start.metersTo(const GeoPoint(41, 29.01)), closeTo(839.2, 1));
    });

    test('is the same in both directions', () {
      const taksim = GeoPoint(41.0370, 28.9850);
      const kadikoy = GeoPoint(40.9903, 29.0275);

      expect(taksim.metersTo(kadikoy), kadikoy.metersTo(taksim));
    });
  });
}
