import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_motion.dart';
import 'package:ucuzpark/presentation/sheet/sheet_room.dart';

/// Where the sheet can rest while a page is visible, and what pulling it
/// farther does. Without that, it springs back.
class SheetStops {
  /// The lowest first.
  List<double> heights = const [0];

  /// The index of the height where the sheet rests. Each page has its own, so
  /// the sheet is the same again when the user comes back to it.
  int rest = 0;

  VoidCallback? onPulledUp;
  VoidCallback? onPulledDown;

  double get height => heights[min(rest, heights.length - 1)];
}

/// Moves the only sheet of the app, for all its pages. It follows the finger,
/// and springs to where it can rest.
class SheetController({required TickerProvider vsync}) {
  /// How long a released sheet would glide on, in seconds.
  static const double _glide = 0.2;

  /// The fastest start of the spring, in pixels per second. A faster one would
  /// shoot far over its goal.
  static const double _fastest = 1600;

  /// How far over its last stop the sheet must be pulled to do something.
  static const double _pull = 90;

  final AnimationController _height = AnimationController.unbounded(
    vsync: vsync,
  );
  SheetStops? _stops;
  double? _goal;
  SheetRoom? _room;
  bool _isHeld = false;
  bool _isAnimated = true;

  /// The height of the sheet in this moment.
  Animation<double> get height => _height;

  /// The part of the map behind the sheet, as soon as it is known where the
  /// sheet will rest. Behind a tall sheet, it stays as it was.
  final ValueNotifier<EdgeInsets> covered = ValueNotifier(EdgeInsets.zero);

  /// Sets the [room] for the sheet, and whether it may move by itself. Some
  /// people turn that off.
  void configure(SheetRoom room, {required bool isAnimated}) {
    _isAnimated = isAnimated;
    // The phone was turned: the sheet starts over.
    if (!room.hasSameScreen(_room)) _goal = null;
    _room = room;
  }

  void dispose() {
    _height.dispose();
    covered.dispose();
  }

  /// Moves to where the sheet rests for the visible page.
  void show(SheetStops stops) {
    if (stops != _stops) _isHeld = false;
    _stops = stops;
    if (!_isHeld && stops.height != _goal) _moveTo(stops.height);
  }

  /// A finger touches the sheet, which stops it.
  void hold() {
    _isHeld = true;
    _height.stop();
  }

  /// Follows the finger by [delta] pixels, upwards if positive. Returns what
  /// is left of it after the sheet has reached its full height.
  double drag(double delta) {
    final stops = _stops;
    if (stops == null || !_isHeld) return 0;

    final height = _height.value;
    if (delta < 0) {
      final below = stops.heights.first - height;
      final isStretched = below >= 0 && stops.onPulledDown == null;
      _height.value +=
          delta * (isStretched ? AppMotion.resistanceAt(below) : 1);
      return 0;
    }
    final goal = min(height + delta, max(height, _topOf(stops)));
    _height.value = goal;
    return height + delta - goal;
  }

  /// The finger lets go with this [velocity], in pixels per second and upwards
  /// if positive. Returns whether the sheet goes on with it. If not, that is up
  /// to the content, which scrolls while the sheet is at its full height and
  /// until it [isScrolled] no more.
  bool release(double velocity, {required bool isScrolled}) {
    final stops = _stops;
    if (stops == null || !_isHeld) return false;
    _isHeld = false;

    final goesOn = velocity > 0 ? _height.value < _topOf(stops) : !isScrolled;
    final end = _height.value + (goesOn ? velocity * _glide : 0);
    final heights = stops.heights;
    stops.rest = heights.indexOf(
      heights.reduce((a, b) => (a - end).abs() <= (b - end).abs() ? a : b),
    );
    _moveTo(stops.height, velocity: goesOn ? velocity : 0);

    if (end > heights.last + _pull) {
      stops.onPulledUp?.call();
    } else if (end < heights.first - _pull) {
      stops.onPulledDown?.call();
    }
    return goesOn;
  }

  /// Moves to the full height, to show more of the content.
  void expand() {
    final stops = _stops;
    if (stops == null || _isHeld) return;
    stops.rest = stops.heights.length - 1;
    if (stops.height != _goal) _moveTo(stops.height);
  }

  /// How far the finger can pull the sheet up.
  double _topOf(SheetStops stops) =>
      stops.onPulledUp == null ? stops.heights.last : _room!.height;

  void _moveTo(double goal, {double? velocity}) {
    final isStart = _goal == null;
    _goal = goal;
    if (_room case final room? when room.showsMap(goal)) {
      covered.value = room.covered(goal);
    }
    if (isStart || !_isAnimated || goal == _height.value) {
      _height.value = goal;
      return;
    }
    _height
        .animateWith(
          SpringSimulation(
            AppMotion.sheet,
            _height.value,
            goal,
            (velocity ?? _height.velocity).clamp(-_fastest, _fastest),
            snapToEnd: true,
          ),
        )
        .ignore();
  }
}
