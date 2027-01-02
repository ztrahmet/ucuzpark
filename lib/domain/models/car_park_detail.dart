import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// What the source only tells about a single car park, not in the list.
class const CarParkDetail({
  required final String address,

  /// Prices as written by the source: "0-1 Saat : 110,00;Tam Gün : 370,00".
  required final String tariff,

  /// How long parking is free, in minutes.
  required final int freeMinutes,

  /// Whether the source counts the free spaces here.
  required final bool isMeasured,

  /// What a month costs, or null if it is not offered.
  final int? monthlyLira,

  /// The corners of the car park. An area ends where it starts, a part of a
  /// street does not. Empty if it is unknown.
  final List<GeoPoint> outline = const [],
}) extends Equatable {
  @override
  List<Object?> get props => [
    address,
    tariff,
    freeMinutes,
    isMeasured,
    monthlyLira,
    outline,
  ];
}
