import 'dart:math';

import 'package:flutter/widgets.dart';

/// How fast and how far the large parts of the app move.
abstract final class AppMotion {
  /// Changing the page.
  static const page = Duration(milliseconds: 220);

  /// The time for [page], or none for those who have turned animations off.
  static Duration pageIn(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? .zero : page;

  /// Moving the map to another place, which starts together with [sheet].
  static const map = Duration(milliseconds: 340);

  /// The sheet hardly swings over its goal.
  static final SpringDescription sheet =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 290),
        bounce: 0.05,
      );

  /// A list that was thrown against its end.
  static final SpringDescription scrollEnd =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 190),
      );

  /// How far something can be pulled past its end at most, in pixels.
  static const double _stretch = 90;

  /// The share of a pull that still moves something which is already this far
  /// past its end.
  static double resistanceAt(double distance) {
    return 0.4 * pow(1 - min(1, distance / _stretch), 2);
  }
}
