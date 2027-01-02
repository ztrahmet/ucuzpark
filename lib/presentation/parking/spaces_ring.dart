import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/format.dart';

/// The free spaces of a car park as a part of a circle, with their number. The
/// circle is dashed if the number may be wrong.
class const SpacesRing(
  final ParkingOption option, {
  required final double size,

  /// The color when only few are left. That of the theme by default.
  final Color? warning,

  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final free = option.freeSpaces?.count;
    final ink = DefaultTextStyle.of(context).style.color!;
    final color = option.hasFewSpaces || (option.isFull && option.isAvailable)
        ? warning ?? context.colors.warning
        : ink;

    return Semantics(
      label: context.l10n.freeSpacesOf(option),
      excludeSemantics: true,
      child: CustomPaint(
        size: .square(size),
        painter: _RingPainter(
          share: free == null
              ? 0
              : min(1, free / max(1, option.carPark.capacity)),
          isDashed: free == null || option.areFreeSpacesOutdated,
          color: color,
          track: ink.withValues(alpha: 0.18),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Padding(
            padding: .all(size * 0.17),
            child: FittedBox(
              fit: .scaleDown,
              child: Text(
                free == null ? '?' : '$free',
                textScaler: .noScaling,
                style: AppText.price(size * 0.3).copyWith(color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _RingPainter({
  /// From 0 to 1.
  required final double share,

  required final bool isDashed,
  required final Color color,
  required final Color track,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * 0.1;
    final circle = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    if (isDashed) {
      const dashes = 24;
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(
          circle,
          i * 2 * pi / dashes,
          0.6 * pi / dashes,
          false,
          paint,
        );
      }
    } else {
      canvas.drawOval(circle, paint);
    }
    if (share > 0) {
      canvas.drawArc(
        circle,
        -pi / 2,
        max(0.06, share) * 2 * pi,
        false,
        paint..color = isDashed ? color.withValues(alpha: 0.5) : color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return share != oldDelegate.share ||
        isDashed != oldDelegate.isDashed ||
        color != oldDelegate.color ||
        track != oldDelegate.track;
  }
}
