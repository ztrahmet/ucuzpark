import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/destination.dart';

enum SearchRadius {
  m500(500),
  km1(1000),
  km2(2000);

  const SearchRadius(this.meters);

  final int meters;
}

/// What the user is looking for: where, for how long, and how far away.
class ParkingSearch extends Equatable {
  const ParkingSearch({
    required this.destination,
    required this.stay,
    required this.radius,
  });

  /// The stays to choose from: 30 minutes to 24 hours. The steps get bigger,
  /// because long price ranges do too.
  static const stays = [
    Duration(minutes: 30),
    Duration(hours: 1),
    Duration(minutes: 90),
    Duration(hours: 2),
    Duration(minutes: 150),
    Duration(hours: 3),
    Duration(hours: 4),
    Duration(hours: 5),
    Duration(hours: 6),
    Duration(hours: 7),
    Duration(hours: 8),
    Duration(hours: 9),
    Duration(hours: 10),
    Duration(hours: 11),
    Duration(hours: 12),
    Duration(hours: 15),
    Duration(hours: 18),
    Duration(hours: 21),
    Duration(hours: 24),
  ];

  final Destination destination;
  final Duration stay;
  final SearchRadius radius;

  @override
  List<Object> get props => [destination, stay, radius];
}
