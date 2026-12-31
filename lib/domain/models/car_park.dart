import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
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

  /// Free spaces as written by the source, which says 1 when it has no data.
  /// Use [freeSpaces] instead.
  final int listedFreeSpaces;

  /// Opening hours as written by the source: "24 Saat" or "08:00-23:00".
  final String workHours;

  /// How long parking is free, in minutes.
  final int freeMinutes;

  /// The free spaces if the list was loaded at [loadedAt], or null if unknown.
  ///
  /// A single free space is only real if the car park [hasBeenMeasured], which
  /// the detail tells.
  FreeSpaces? freeSpaces(DateTime loadedAt, {required bool hasBeenMeasured}) {
    if (listedFreeSpaces == 1 && !hasBeenMeasured) return null;
    return FreeSpaces(listedFreeSpaces, measuredAt: loadedAt);
  }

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
