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

  /// The distances to choose from.
  static const radii = [500, 1000, 2000];

  final Destination destination;
  final Visit visit;
  final int radiusInMeters;

  @override
  List<Object> get props => [destination, visit, radiusInMeters];
}
