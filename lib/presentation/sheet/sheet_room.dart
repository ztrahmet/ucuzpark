import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// How tall the sheet is for a page.
enum SheetSize {
  /// As tall as the header of the page.
  header,

  /// Half of the screen. It can be pulled up, and down to its header.
  resizable,

  /// Like [resizable], but always at least half of the screen.
  atLeastHalf,

  /// Nearly the whole screen. Pulling it down leads back to the map.
  full,
}

/// The room for the sheet on the screen: over the lower part of the map, or
/// beside it on a wide screen.
class const SheetRoom._(
  final Size _screen,
  final EdgeInsets _padding, {
  required final bool isBeside,
}) extends Equatable {
  factory of(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return SheetRoom._(
      screen,
      MediaQuery.viewPaddingOf(context),
      isBeside: screen.width > screen.height && screen.width >= 560,
    );
  }

  /// The buttons above the map, which stay visible above most pages.
  static const double _topBar = 72;

  double get width =>
      isBeside ? min(440, _screen.width / 2) + _padding.left : _screen.width;

  /// The height of the largest sheet.
  double get height => _screen.height - _padding.top - (isBeside ? 0 : 12);

  /// Where a sheet of this [size] can rest, the lowest first, and the index of
  /// where it starts.
  (List<double>, int) stopsFor(SheetSize size, {required double header}) {
    final low = min(height, header + _padding.bottom);
    if (size == .header) return ([low], 0);
    if (size == .full || isBeside) return ([height], 0);

    final top = _screen.height - _padding.top - _topBar;
    if (size == .atLeastHalf) {
      return ([min(top, max(0.58 * _screen.height, 436)), top], 0);
    }
    final half = min(top, 0.56 * _screen.height);
    return ([min(low, half), half, top], 1);
  }

  /// Whether a sheet of this height leaves enough of the map to look at.
  bool showsMap(double height) => isBeside || height <= _mostCovered;

  /// The part of the map behind a sheet of this height.
  EdgeInsets covered(double height) => isBeside
      ? EdgeInsets.only(left: width)
      : EdgeInsets.only(bottom: height.clamp(0, _mostCovered));

  double get _mostCovered => 0.75 * _screen.height;

  /// Only false after the phone was turned. Something may also take a part of
  /// the same screen.
  bool hasSameScreen(SheetRoom? other) => _screen == other?._screen;

  @override
  List<Object> get props => [_screen, _padding, isBeside];
}
