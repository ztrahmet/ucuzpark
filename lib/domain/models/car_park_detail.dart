import 'package:equatable/equatable.dart';

/// What the source only tells about a single car park, not in the list.
class CarParkDetail extends Equatable {
  const CarParkDetail({
    required this.carParkId,
    required this.address,
    required this.tariff,
    required this.freeSpaces,
    required this.updatedAt,
  });

  final int carParkId;
  final String address;

  /// Prices as written by the source: "0-1 Saat : 110,00;Tam Gün : 370,00".
  final String tariff;

  /// Null when unknown, which is not the same as 0 (full).
  final int? freeSpaces;

  /// When [freeSpaces] was measured, in UTC. Null when it never was.
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    carParkId,
    address,
    tariff,
    freeSpaces,
    updatedAt,
  ];
}
