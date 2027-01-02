import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';

/// What the map looks at, and how close. At zoom 0, the world is 512 pixels
/// wide, and each level doubles that.
class const MapCamera({
  required final GeoPoint center,
  required final double zoom,
}) {
  /// Shows the [area] as large as possible in the part of a map with this
  /// [size] that is not [covered].
  ///
  /// The map could find this out itself, but it still has its old size right
  /// after the phone was turned.
  factory showing(
    MapArea area, {
    required Size size,
    required EdgeInsets covered,
  }) {
    final bounds = area.points
        .map((point) => point.onWorld & Size.zero)
        .reduce((a, b) => a.expandToInclude(b));
    final visible = (covered + area.margin).deflateSize(size);
    final scale = min(
      visible.width / max(bounds.width, 1e-9),
      visible.height / max(bounds.height, 1e-9),
    );
    return MapCamera(
      center: bounds.center.onEarth,
      zoom: (log(max(1, scale) / 512) / ln2).clamp(
        minZoom,
        area.isExact ? maxZoom : _maxUsefulZoom,
      ),
    );
  }

  static const double minZoom = 8;
  static const double maxZoom = 17.5;
  static const double _maxUsefulZoom = 16.5;
}

extension on GeoPoint {
  /// The place on a map of the world with the size 1 (Web Mercator).
  Offset get onWorld {
    final sine = sin(latitude * pi / 180);
    return Offset(
      longitude / 360 + 0.5,
      0.5 - log((1 + sine) / (1 - sine)) / (4 * pi),
    );
  }
}

extension on Offset {
  /// The opposite of `onWorld`.
  GeoPoint get onEarth {
    final north = exp((0.5 - dy) * 2 * pi);
    return GeoPoint((2 * atan(north) - pi / 2) * 180 / pi, (dx - 0.5) * 360);
  }
}
