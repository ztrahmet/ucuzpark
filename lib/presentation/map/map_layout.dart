import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';
import 'package:ucuzpark/presentation/map/price_label.dart';

/// What the map shows.
class const ParkingMapContent({
  /// What the open page is about. Null leaves the map to the user.
  final MapArea? area,

  /// The car parks, best first.
  final List<ParkingOption> options = const [],

  /// Whether to show the prices of [options], or only where they are.
  final bool hasPrices = false,

  /// The car park whose page is open.
  final ParkingOption? selected,

  final Destination? destination,

  /// The car park that is connected with [destination].
  final ParkingOption? target,

  /// How far away a car park may be. Null hides the circle.
  final int? radiusInMeters,

  /// Where the phone is, if that is known.
  final GeoPoint? phone,
});

/// A price on the map.
typedef MapLabel = ({
  ParkingOption option,
  String text,
  Rect rect,
  bool isBest,
  bool isSelected,
});

/// Where everything is on the screen.
class const MapLayout({
  /// Drawn in this order.
  required final List<MapLabel> labels,

  required final List<(ParkingOption, Offset)> dots,
  required final TextScaler textScaler,
  final Offset? destination,

  /// Of the circle around [destination].
  final double? radius,

  /// The point of the circle where the user can pull it.
  final Offset? handle,

  /// The car park that is connected with [destination].
  final Offset? target,

  final List<Offset> outline = const [],
  final Offset? phone,
}) {
  factory of(
    ParkingMapContent content,
    MapPositions positions, {
    required String Function(int? kurus) price,
    required TextScaler textScaler,
  }) {
    Offset? at(GeoPoint? point) =>
        point == null ? null : positions.toScreen([point]).single;

    final ParkingMapContent(:options, :selected, :hasPrices) = content;
    final center = content.destination?.location;
    final destination = at(center);
    final edge = switch (content.radiusInMeters) {
      final meters? => at(center?.moved(east: meters.toDouble())),
      null => null,
    };
    final radius = edge == null ? null : edge.dx - destination!.dx;
    final outline = positions.toScreen(selected?.detail?.outline ?? const []);
    final pin = destination == null
        ? null
        : _around(destination - const Offset(0, 24), const Size(32, 44));

    final labels = <MapLabel>[];
    final dots = <(ParkingOption, Offset)>[];
    // The pin must stay visible.
    final taken = [?pin];

    void place(ParkingOption option, Offset center) {
      final id = option.carPark.id;
      final isSelected = id == selected?.carPark.id;
      if (!hasPrices && !isSelected) return dots.add((option, center));

      final isBest =
          hasPrices &&
          option.isAvailable &&
          id == options.firstOrNull?.carPark.id;
      final isLarge = isBest || isSelected;
      final text = price(option.kurus);
      final size = _sizeOf(text, isLarge: isLarge, textScaler: textScaler);

      var rect = _around(center, size);
      if (isSelected && outline.isNotEmpty) {
        final top = outline.map((corner) => corner.dy).reduce(min);
        rect = _around(Offset(center.dx, top - size.height / 2 - 6), size);
      } else if (isBest && pin != null && rect.overlaps(pin)) {
        rect = _around(Offset(center.dx, pin.top - size.height / 2), size);
      }

      // The better one keeps its price, the others are dots until there is
      // room.
      if (!isLarge && taken.any(rect.overlaps)) {
        return dots.add((option, center));
      }
      taken.add(rect);
      labels.add((
        option: option,
        text: text,
        rect: rect,
        isBest: isBest,
        isSelected: isSelected,
      ));
    }

    // The page knows more about it than the list, such as the visit.
    if (selected != null) place(selected, at(selected.carPark.location)!);
    final places = positions.toScreen([
      for (final option in options) option.carPark.location,
    ]);
    for (final (index, option) in options.indexed) {
      if (option.carPark.id != selected?.carPark.id) {
        place(option, places[index]);
      }
    }

    return MapLayout(
      // The better ones are drawn on top.
      labels: labels.reversed.toList(),
      dots: dots,
      textScaler: textScaler,
      destination: destination,
      radius: radius,
      handle: radius == null ? null : _handleAt(destination!, radius, taken),
      target: destination == null ? null : at(content.target?.carPark.location),
      outline: outline,
      phone: at(content.phone),
    );
  }

  static Rect _around(Offset center, Size size) =>
      Rect.fromCenter(center: center, width: size.width, height: size.height);

  /// The right side of the circle, or a bit along it where no price is.
  static Offset _handleAt(Offset center, double radius, List<Rect> taken) {
    final places = [
      for (final angle in const [0.0, 0.35, -0.35, 0.7, -0.7])
        center + Offset.fromDirection(angle, radius),
    ];
    return places.firstWhere(
      (place) => !taken.any(_around(place, const Size(84, 48)).overlaps),
      orElse: () => places.first,
    );
  }

  static final _sizes = <(String, bool, double), Size>{};

  /// Measuring a text is slow, and the map draws the same ones in every frame.
  static Size _sizeOf(
    String text, {
    required bool isLarge,
    required TextScaler textScaler,
  }) {
    return _sizes.putIfAbsent((text, isLarge, textScaler.scale(1)), () {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: PriceLabel.style(isLarge: isLarge),
        ),
        textDirection: .ltr,
        textScaler: textScaler,
      )..layout();
      final Size(:width, :height) = painter.size;
      painter.dispose();
      return isLarge
          ? Size(width + 30, height + 20)
          : Size(width + 22, height + 14);
    });
  }

  /// The car park at a [position], which a finger may miss by [reach].
  int? carParkAt(Offset position, {required double reach}) {
    for (final label in labels.reversed) {
      if (label.rect.inflate(6).contains(position)) {
        return label.option.carPark.id;
      }
    }
    double distance((ParkingOption, Offset) dot) =>
        (dot.$2 - position).distance;
    final near = dots.where((dot) => distance(dot) <= reach).toList()
      ..sort((a, b) => distance(a).compareTo(distance(b)));
    return near.firstOrNull?.$1.carPark.id;
  }
}
