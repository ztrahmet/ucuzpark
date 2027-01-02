import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';
import 'package:ucuzpark/presentation/map/map_layout.dart';

/// Decides what the map shows: what the open page asks for, or what the user
/// has moved it to.
class MapFocus(var ParkingMapContent _content, var Rect _visible) {
  MapArea _area = _content.area ?? _start(_content.phone);

  /// Whether the map is still where the app has started.
  bool _isStart = _content.area == null;

  /// Whether the user may have moved the map away from [area].
  bool _isTouched = false;

  /// What the map showed before the page of a car park was opened, and what
  /// was asked for then.
  ({MapArea? asked, MapArea shown})? _before;

  MapArea get area => _area;

  static MapArea _start(GeoPoint? phone) {
    return MapArea.around(phone ?? Istanbul.center, radiusInMeters: 1700);
  }

  /// A finger is on the map.
  void touch() {
    _isStart = false;
    _isTouched = true;
  }

  /// Follows a change of the [content] or the [visible] part of the map, while
  /// [positions] still tells what the map showed until now.
  void update(
    ParkingMapContent content,
    Rect visible,
    MapPositions? positions,
  ) {
    final old = _content;
    final isNewArea = content.area != old.area;
    if (_isTouched && (isNewArea || visible != _visible)) {
      _isTouched = false;
      // A map that has not started yet was not moved either.
      if (positions != null) {
        _area = MapArea.exactly(
          positions.toPoint(_visible.topLeft),
          positions.toPoint(_visible.bottomRight),
        );
      }
    }
    _content = content;
    _visible = visible;

    if (!isNewArea) {
      if (_isStart) _area = _start(content.phone);
      return;
    }
    _isStart = false;
    final (wasCarPark, isCarPark) = (
      old.selected != null,
      content.selected != null,
    );
    if (isCarPark && !wasCarPark) _before = (asked: old.area, shown: _area);

    final asked = content.area;
    _area = switch (_before) {
      final before?
          when wasCarPark &&
              !isCarPark &&
              (asked == null || asked == before.asked) =>
        before.shown,
      _ => asked ?? _area,
    };
  }
}
