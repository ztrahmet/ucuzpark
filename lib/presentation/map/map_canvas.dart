import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// Draws the map itself. The app uses MapLibre, and tests a simple fake.
abstract interface class MapCanvas {
  /// Shows [area] in the part of the map that is not [covered] by something
  /// else, and moves there again whenever one of them changes.
  ///
  /// [overlay] is drawn on top, and again with every movement of the map.
  Widget build({
    required AppColors colors,
    required MapArea area,
    required EdgeInsets covered,
    required ValueChanged<Offset> onTap,
    required Widget Function(MapPositions positions) overlay,
  });
}

/// Where places are on the screen right now.
abstract interface class MapPositions {
  List<Offset> toScreen(List<GeoPoint> points);

  GeoPoint toPoint(Offset position);
}

/// A part of the map, given by [points] that must be visible.
class MapArea extends Equatable {
  const new(this.points)
    : margin = const EdgeInsets.fromLTRB(48, 60, 48, 60),
      isExact = false;

  new around(GeoPoint center, {required double radiusInMeters})
    : points = [
        center.moved(north: radiusInMeters, east: radiusInMeters),
        center.moved(north: -radiusInMeters, east: -radiusInMeters),
      ],
      margin = const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
      isExact = false;

  /// From one corner to the opposite one.
  new exactly(GeoPoint corner, GeoPoint other)
    : points = [corner, other],
      margin = EdgeInsets.zero,
      isExact = true;

  final List<GeoPoint> points;

  /// Room for the pin, prices and the handle of the circle, which are larger
  /// than their point.
  final EdgeInsets margin;

  /// Whether a small area is enlarged as far as the map can, and not only as
  /// far as it is useful.
  final bool isExact;

  @override
  List<Object> get props => [points, margin, isExact];
}
