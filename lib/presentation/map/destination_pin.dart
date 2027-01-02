import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// Shows the destination in a [Stack]. The user can drag it somewhere else.
class const DestinationPin({
  /// Where the tip of the pin is.
  required final Offset position,

  required final ValueChanged<Offset> onMoved,
  super.key,
}) extends StatefulWidget {
  @override
  State<DestinationPin> createState() => _DestinationPinState();
}

class _DestinationPinState extends State<DestinationPin> {
  /// Where a finger holds it.
  Offset? _held;

  @override
  Widget build(BuildContext context) {
    final position = _held ?? widget.position;

    return Positioned(
      left: position.dx - 24,
      top: position.dy - 50,
      child: GestureDetector(
        behavior: .opaque,
        onPanStart: (_) => setState(() => _held = position),
        onPanUpdate: (details) {
          setState(() => _held = _held! + details.delta);
        },
        onPanEnd: (_) {
          final held = _held!;
          setState(() => _held = null);
          widget.onMoved(held);
        },
        onPanCancel: () => setState(() => _held = null),
        child: Semantics(
          label: context.l10n.mapDestination,
          child: CustomPaint(
            size: const Size(48, 52),
            painter: _PinPainter(context.colors),
          ),
        ),
      ),
    );
  }
}

/// A pin whose tip is at the destination.
class const _PinPainter(final AppColors colors) extends CustomPainter {
  static final Path _shape = parseSvgPath(
    'M18 45C18 45 34 29 34 17.5A16 16 0 1 0 2 17.5C2 29 18 45 18 45z',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(6, 5)
      ..drawPath(_shape, Paint()..color = colors.ink)
      ..drawPath(
        _shape,
        Paint()
          ..color = colors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(
        const Offset(18, 17.5),
        5.5,
        Paint()..color = colors.surface,
      );
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) => colors != oldDelegate.colors;
}
