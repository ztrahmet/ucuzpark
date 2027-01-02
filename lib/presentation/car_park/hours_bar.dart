import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// A day from 00 to 24 with the opening hours, and the visit on top. The part
/// of the visit when it is closed has another color.
class const HoursBar({
  required final OpeningHours hours,
  required final DateTime arrival,
  required final Duration stay,

  /// For the part of the visit when the car park is closed. Null if there is
  /// none.
  required final Color? closedColor,

  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ExcludeSemantics(
      child: Column(
        children: [
          ClipRRect(
            borderRadius: .circular(9),
            child: CustomPaint(
              size: const Size(double.infinity, 26),
              painter: _DayPainter(
                open: (hours.opensAt, hours.openFor),
                visit: (timeOfDayInIstanbul(arrival), stay),
                closed: closedColor == null ? null : _closedPart,
                closedColor: closedColor,
                colors: colors,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              for (final hour in const ['00', '06', '12', '18', '24'])
                Text(
                  hour,
                  style: AppText.small.copyWith(
                    fontSize: 13,
                    color: colors.muted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  (Duration, Duration) get _closedPart {
    const day = Duration(days: 1);
    final start = timeOfDayInIstanbul(arrival);
    final sinceOpening = (start - hours.opensAt).inMinutes % day.inMinutes;
    final openLeft = hours.openFor - Duration(minutes: sinceOpening);
    final closed = day - hours.openFor;
    // It may open again during the visit.
    return openLeft > Duration.zero
        ? (start + openLeft, _min(stay - openLeft, closed))
        : (start, _min(stay, closed + openLeft));
  }

  static Duration _min(Duration a, Duration b) => a < b ? a : b;
}

/// Each part is a start and a length. It may go past midnight.
class const _DayPainter({
  required final (Duration, Duration) open,
  required final (Duration, Duration) visit,
  required final (Duration, Duration)? closed,
  required final Color? closedColor,
  required final AppColors colors,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = colors.line
      ..strokeWidth = 2;
    for (var x = -size.height; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
    for (final part in _rects(open, size)) {
      canvas.drawRect(part, Paint()..color = colors.ink);
    }
    void drawOnTop((Duration, Duration) part, Color color) {
      for (final rect in _rects(part, size)) {
        final shape = RRect.fromRectAndRadius(
          Rect.fromLTRB(
            rect.left,
            5,
            max(rect.right, rect.left + 6),
            size.height - 5,
          ),
          const Radius.circular(5),
        );
        canvas
          ..drawRRect(shape.inflate(2), Paint()..color = colors.raised)
          ..drawRRect(shape, Paint()..color = color);
      }
    }

    drawOnTop(visit, colors.accent);
    if (closed case final closed?) drawOnTop(closed, closedColor!);
  }

  static List<Rect> _rects((Duration, Duration) part, Size size) {
    const day = Duration.minutesPerDay;
    final start = part.$1.inMinutes % day;
    final length = min(part.$2.inMinutes, day);
    Rect rect(int from, int to) => Rect.fromLTRB(
      from / day * size.width,
      0,
      to / day * size.width,
      size.height,
    );
    return [
      rect(start, min(start + length, day)),
      if (start + length > day) rect(0, start + length - day),
    ];
  }

  @override
  bool shouldRepaint(_DayPainter oldDelegate) {
    return open != oldDelegate.open ||
        visit != oldDelegate.visit ||
        closed != oldDelegate.closed ||
        closedColor != oldDelegate.closedColor ||
        colors != oldDelegate.colors;
  }
}
