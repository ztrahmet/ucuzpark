import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/visit.dart';

enum ResultOrder { cheapest, nearest }

/// What the user is looking for: where, when, how far away, and what matters
/// most.
class const ParkingSearch({
  required final Destination destination,
  required final Visit visit,
  required final int radiusInMeters,
  final ResultOrder order = .cheapest,

  /// Whether the half price for Park and Ride counts.
  final bool usesParkAndRide = false,
}) extends Equatable {
  /// The distances to choose from. Within 500 m of many places there is no car
  /// park, but within 3 km there nearly always is one.
  static const radii = [500, 750, 1000, 1500, 2000, 3000];

  @override
  List<Object> get props => [
    destination,
    visit,
    radiusInMeters,
    order,
    usesParkAndRide,
  ];
}
