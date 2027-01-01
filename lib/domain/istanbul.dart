import 'package:ucuzpark/domain/models/geo_point.dart';

/// The area this app is about: Istanbul province, as a rectangle.
abstract final class Istanbul {
  static const west = 27.95;
  static const south = 40.8;
  static const east = 29.95;
  static const north = 41.6;

  static const center = GeoPoint(41.0258, 28.9984);

  static bool contains(GeoPoint point) {
    return point.latitude >= south &&
        point.latitude <= north &&
        point.longitude >= west &&
        point.longitude <= east;
  }
}
