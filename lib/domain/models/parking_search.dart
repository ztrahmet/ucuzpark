import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/visit.dart';

enum SearchRadius {
  m500(500),
  km1(1000),
  km2(2000);

  SearchRadius(this.meters);

  final int meters;
}

/// What the user is looking for: where, when, and how far away.
class ParkingSearch extends Equatable {
  const ParkingSearch({
    required this.destination,
    required this.visit,
    required this.radius,
  });

  final Destination destination;
  final Visit visit;
  final SearchRadius radius;

  @override
  List<Object> get props => [destination, visit, radius];
}
