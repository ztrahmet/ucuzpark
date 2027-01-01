import 'package:equatable/equatable.dart';

/// What the source only tells about a single car park, not in the list.
class CarParkDetail extends Equatable {
  const CarParkDetail({
    required this.address,
    required this.tariff,
    required this.isMeasured,
  });

  final String address;

  /// Prices as written by the source: "0-1 Saat : 110,00;Tam Gün : 370,00".
  final String tariff;

  /// Whether the source counts the free spaces here.
  final bool isMeasured;

  @override
  List<Object> get props => [address, tariff, isMeasured];
}
