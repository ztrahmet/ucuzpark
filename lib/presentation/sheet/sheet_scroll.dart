import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/sheet/sheet_controller.dart';

/// Scrolls the content of a page, and moves the sheet with the same finger. On
/// the way up, the sheet comes first, and on the way down the content. So the
/// content is only scrolled while the sheet is at its full height.
class SheetScrollController(final SheetController _sheet)
    extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SheetScrollPosition(
      _sheet,
      physics: physics,
      context: context,
      oldPosition: oldPosition,
    );
  }
}

class _SheetScrollPosition(
  final SheetController _sheet, {
  required super.physics,
  required super.context,
  super.oldPosition,
}) extends ScrollPositionWithSingleContext {
  /// Whether the finger is on this page. Layout changes also end with
  /// [goBallistic], on all pages.
  bool _isTouched = false;

  double get _scrolled => max(0, pixels - minScrollExtent);

  @override
  ScrollHoldController hold(VoidCallback holdCancelCallback) {
    _isTouched = true;
    _sheet.hold();
    return super.hold(holdCancelCallback);
  }

  /// Here, a positive [delta] is downwards.
  @override
  void applyUserOffset(double delta) {
    final double forContent;
    if (delta > 0) {
      forContent = min(delta, _scrolled);
      _sheet.drag(forContent - delta);
    } else {
      forContent = -_sheet.drag(-delta);
    }
    if (forContent != 0) super.applyUserOffset(forContent);
  }

  @override
  void goBallistic(double velocity) {
    final isReleased = _isTouched;
    _isTouched = false;
    final isForSheet =
        isReleased && _sheet.release(velocity, isScrolled: _scrolled > 0);
    super.goBallistic(isForSheet ? 0 : velocity);
  }

  /// Something asks for a part of the content, such as a screen reader.
  @override
  Future<void> moveTo(
    double to, {
    Duration? duration,
    Curve? curve,
    bool? clamp = true,
  }) {
    if (to > pixels) _sheet.expand();
    return super.moveTo(to, duration: duration, curve: curve, clamp: clamp);
  }
}
