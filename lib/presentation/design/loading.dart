import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/tiles.dart';

/// A box that pulses where content is still loading.
class const Skeleton({required final double height, super.key})
    extends StatefulWidget {
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.4).animate(_controller),
      child: Container(
        height: widget.height,
        margin: const .only(bottom: 8),
        decoration: BoxDecoration(
          color: context.colors.raised,
          borderRadius: .circular(Tile.radius),
        ),
      ),
    );
  }
}

/// A circle that turns while something is loading.
class const Spinner({final double size = 22, super.key})
    extends StatefulWidget {
  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color!;

    return Semantics(
      label: context.l10n.loading,
      child: RotationTransition(
        turns: _controller,
        child: CustomPaint(
          size: .square(widget.size),
          painter: _ArcPainter(color),
        ),
      ),
    );
  }
}

class const _ArcPainter(final Color color) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      (Offset.zero & size).deflate(2),
      0,
      pi * 1.4,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => color != oldDelegate.color;
}
