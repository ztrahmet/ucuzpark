import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_motion.dart';

/// Everything that scrolls springs back at its end.
class const AppScrolling() extends ScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const _SpringyPhysics(parent: RangeMaintainingScrollPhysics());
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Goes less far over the end than on iOS, and comes back faster.
class const _SpringyPhysics({super.parent}) extends BouncingScrollPhysics {
  @override
  _SpringyPhysics applyTo(ScrollPhysics? ancestor) {
    return _SpringyPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => AppMotion.scrollEnd;

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // Above the start if negative, below the end if positive.
    final past =
        min(0, position.pixels - position.minScrollExtent) +
        max<double>(0, position.pixels - position.maxScrollExtent);
    final isPulling = past != 0 && past.sign == -offset.sign;
    return isPulling ? offset * AppMotion.resistanceAt(past.abs()) : offset;
  }
}
