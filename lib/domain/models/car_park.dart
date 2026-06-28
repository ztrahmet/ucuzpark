import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

enum CarParkType { openAir, covered, onStreet, other }

/// A car park as it appears in the list of all car parks.
class CarPark extends Equatable {
  const CarPark({
    required this.id,
    required this.name,
    required this.district,
    required this.location,
    required this.type,
    required this.capacity,
    required this.listedFreeSpaces,
    required this.workHours,
    required this.freeMinutes,
  });

  final int id;
  final String name;
  final String district;
  final GeoPoint location;
  final CarParkType type;
  final int capacity;

  /// Free spaces according to the list, which says 1 when it has no data.
  ///
  /// Only the detail shows whether the number is real.
  final int listedFreeSpaces;

  /// [listedFreeSpaces], or null if it may only stand for "no data".
  int? get listedFreeSpacesIfKnown {
    return listedFreeSpaces == 1 ? null : listedFreeSpaces;
  }

  /// Opening hours as written by the source: "24 Saat" or "08:00-23:00".
  final String workHours;

  /// How long parking is free, in minutes.
  final int freeMinutes;

  @override
  List<Object> get props => [
    id,
    name,
    district,
    location,
    type,
    capacity,
    listedFreeSpaces,
    workHours,
    freeMinutes,
  ];
}
