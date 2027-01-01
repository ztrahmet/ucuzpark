import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/visit.dart';

/// What the user is looking for: where, when, and how far away.
class ParkingSearch extends Equatable {
  const ParkingSearch({
    required this.destination,
    required this.visit,
    required this.radiusInMeters,
  });

  /// The distances to choose from. Within 500 m of many places there is no car
  /// park, but within 3 km there nearly always is one.
  static const radii = [500, 750, 1000, 1500, 2000, 3000];

  final Destination destination;
  final Visit visit;
  final int radiusInMeters;

  @override
  List<Object> get props => [destination, visit, radiusInMeters];
}
