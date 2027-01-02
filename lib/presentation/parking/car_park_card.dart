import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/morph.dart';
import 'package:ucuzpark/presentation/design/tiles.dart';

/// The box of a car park in the list, which becomes the one on its page. It is
/// gold for the best or chosen one.
class const CarParkCard({
  required final int id,
  required final bool isMarked,
  required final EdgeInsets padding,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  static const double radius = Tile.radius;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accent;

    return Morph(
      tag: (CarParkCard, id),
      decoration: BoxDecoration(
        color: isMarked ? accent : accent.withValues(alpha: 0),
        borderRadius: .circular(radius),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
