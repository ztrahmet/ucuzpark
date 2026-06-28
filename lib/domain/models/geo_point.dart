import 'dart:math';

import 'package:equatable/equatable.dart';

/// A position in degrees.
class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  static const _earthRadiusInMeters = 6371000;

  final double latitude;
  final double longitude;

  /// The straight-line distance to [other], from the haversine formula.
  double metersTo(GeoPoint other) {
    final fromLatitude = _radians(latitude);
    final toLatitude = _radians(other.latitude);
    final halfLatitude = (toLatitude - fromLatitude) / 2;
    final halfLongitude = _radians(other.longitude - longitude) / 2;

    final a =
        pow(sin(halfLatitude), 2) +
        cos(fromLatitude) * cos(toLatitude) * pow(sin(halfLongitude), 2);
    return 2 * _earthRadiusInMeters * asin(sqrt(a));
  }

  static double _radians(double degrees) => degrees * pi / 180;

  @override
  List<Object> get props => [latitude, longitude];
}
