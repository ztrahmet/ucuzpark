import 'dart:math';

import 'package:equatable/equatable.dart';

/// A position in degrees.
class const GeoPoint(final double latitude, final double longitude)
    extends Equatable {
  static const _earthRadiusInMeters = 6371000;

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

  /// The point this many meters to the [north] and [east].
  GeoPoint moved({double north = 0, double east = 0}) {
    const metersPerDegree = _earthRadiusInMeters * pi / 180;
    return GeoPoint(
      latitude + north / metersPerDegree,
      longitude + east / (metersPerDegree * cos(_radians(latitude))),
    );
  }

  static double _radians(double degrees) => degrees * pi / 180;

  @override
  List<Object> get props => [latitude, longitude];
}
