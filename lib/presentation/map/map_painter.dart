import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/map/map_layout.dart';

/// Draws what nobody can tap directly.
class const MapPainter(final MapLayout layout, final AppColors colors)
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final MapLayout(:destination, :radius, :target, :outline, :phone) = layout;
    if (destination != null && radius != null) {
      _paintCircle(canvas, destination, radius);
    }
    if (destination != null && target != null) {
      _paintWay(canvas, destination, target);
    }
    if (outline.isNotEmpty) _paintOutline(canvas, outline);
    for (final (option, place) in layout.dots) {
      _paintDot(canvas, place, isUsable: option.isAvailable);
    }
    if (phone != null) _paintPhone(canvas, phone);
  }

  Paint get _line => Paint()
    ..color = colors.ink
    ..style = .stroke
    ..strokeWidth = 2;

  void _paintCircle(Canvas canvas, Offset center, double radius) {
    final area = Paint()..color = colors.ink.withValues(alpha: 0.05);
    canvas
      ..drawCircle(center, radius, area)
      ..drawCircle(center, radius, _line);
  }

  void _paintWay(Canvas canvas, Offset from, Offset to) {
    final way = to - from;
    final dot = Paint()..color = colors.ink;
    for (var at = 0.0; at < way.distance; at += 7) {
      canvas.drawCircle(
        from + Offset.fromDirection(way.direction, at),
        1.3,
        dot,
      );
    }
  }

  void _paintOutline(Canvas canvas, List<Offset> corners) {
    final shape = Path()..addPolygon(corners, false);
    final fill = Paint()..color = colors.accent;
    // A part of a street does not end where it starts.
    if ((corners.first - corners.last).distance < 1) {
      canvas
        ..drawPath(shape, fill)
        ..drawPath(shape, _line);
    } else {
      canvas
        ..drawPath(shape, _line..strokeWidth = 11)
        ..drawPath(
          shape,
          fill
            ..style = .stroke
            ..strokeWidth = 7,
        );
    }
  }

  void _paintDot(Canvas canvas, Offset place, {required bool isUsable}) {
    final radius = isUsable ? 5.5 : 4.0;
    final dot = Paint()..color = isUsable ? colors.ink : colors.muted;
    canvas
      ..drawCircle(place, radius + 2, Paint()..color = colors.surface)
      ..drawCircle(place, radius, dot);
  }

  void _paintPhone(Canvas canvas, Offset place) {
    final glow = Paint()..color = colors.location.withValues(alpha: 0.24);
    canvas
      ..drawCircle(place, 19, glow)
      ..drawCircle(place, 11, Paint()..color = AppColors.light.surface)
      ..drawCircle(place, 7.5, Paint()..color = colors.location);
  }

  @override
  bool shouldRepaint(MapPainter oldDelegate) => true;
}
