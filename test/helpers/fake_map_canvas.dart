import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';

/// An empty map without a network, where every place has an exact position.
class FakeMapCanvas implements MapCanvas {
  /// Whether the map has started. Before that, no place has a position.
  bool isReady = true;

  /// What was shown last.
  late MapArea area;
  late AppColors colors;
  late EdgeInsets covered;
  late MapPositions positions;

  Offset positionOf(GeoPoint point) => positions.toScreen([point]).single;

  @override
  Widget build({
    required AppColors colors,
    required MapArea area,
    required EdgeInsets covered,
    required ValueChanged<Offset> onTap,
    required Widget Function(MapPositions positions) overlay,
  }) {
    this.area = area;
    this.colors = colors;
    this.covered = covered;
    return _FakeMap(
      canvas: this,
      background: colors.map,
      area: area,
      covered: covered,
      onTap: onTap,
      overlay: overlay,
    );
  }
}

/// Like the real map, it can be moved and pinched, and goes to its area when
/// that or the covered part changes.
class const _FakeMap({
  required final FakeMapCanvas canvas,
  required final Color background,
  required final MapArea area,
  required final EdgeInsets covered,
  required final ValueChanged<Offset> onTap,
  required final Widget Function(MapPositions positions) overlay,
}) extends StatefulWidget {
  @override
  State<_FakeMap> createState() => _FakeMapState();
}

class _FakeMapState extends State<_FakeMap> {
  _FlatPositions? _moved;
  double _scaled = 1;

  @override
  void didUpdateWidget(_FakeMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.area != widget.area || oldWidget.covered != widget.covered) {
      _moved = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final visible = widget.covered.deflateRect(
          Offset.zero & constraints.biggest,
        );
        final positions = _moved ?? _FlatPositions.of(widget.area, visible);
        widget.canvas.positions = positions;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (details) => widget.onTap(details.localPosition),
                onScaleStart: (_) => _scaled = 1,
                onScaleUpdate: (details) => setState(() {
                  _moved = (_moved ?? positions).changed(
                    details.focalPointDelta,
                    scale: details.scale / _scaled,
                  );
                  _scaled = details.scale;
                }),
                child: ColoredBox(color: widget.background),
              ),
            ),
            if (widget.canvas.isReady)
              Positioned.fill(child: widget.overlay(positions)),
          ],
        );
      },
    );
  }
}

class const _FlatPositions(
  /// Where [_center] is on the screen.
  final Offset _middle,
  final GeoPoint _center,
  final double _scale,
) implements MapPositions {
  factory of(MapArea area, Rect visible) {
    final latitudes = area.points.map((point) => point.latitude);
    final longitudes = area.points.map((point) => point.longitude);
    final room = area.margin.deflateRect(visible);
    return _FlatPositions(
      room.center,
      GeoPoint(_middleOf(latitudes), _middleOf(longitudes)),
      min(
        room.height / max(_sizeOf(latitudes), 1e-6),
        room.width / max(_sizeOf(longitudes) * _squeeze, 1e-6),
      ),
    );
  }

  /// A degree to the east is shorter than one to the north.
  static final double _squeeze = cos(41 * pi / 180);

  static double _middleOf(Iterable<double> values) {
    return (values.reduce(min) + values.reduce(max)) / 2;
  }

  static double _sizeOf(Iterable<double> values) {
    return values.reduce(max) - values.reduce(min);
  }

  _FlatPositions changed(Offset way, {required double scale}) {
    return _FlatPositions(_middle + way, _center, _scale * scale);
  }

  @override
  List<Offset> toScreen(List<GeoPoint> points) => [
    for (final point in points)
      _middle +
          Offset(
            (point.longitude - _center.longitude) * _squeeze * _scale,
            (_center.latitude - point.latitude) * _scale,
          ),
  ];

  @override
  GeoPoint toPoint(Offset position) {
    final way = (position - _middle) / _scale;
    return GeoPoint(
      _center.latitude - way.dy,
      _center.longitude + way.dx / _squeeze,
    );
  }
}
