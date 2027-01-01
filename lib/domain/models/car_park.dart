import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/opening_hours.dart';

enum CarParkType { openAir, covered, onStreet, other }

/// The facts about a car park that rarely change.
class CarPark extends Equatable {
  const CarPark({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    required this.capacity,
    required this.workHours,
    required this.freeMinutes,
  });

  final int id;
  final String name;
  final GeoPoint location;
  final CarParkType type;
  final int capacity;

  /// Opening hours as written by the source: "24 Saat" or "08:00-23:00".
  final String workHours;

  /// How long parking is free, in minutes.
  final int freeMinutes;

  bool get isOnStreet => type == CarParkType.onStreet;

  /// Null if [workHours] cannot be read.
  OpeningHours? get openingHours => OpeningHours.tryParse(workHours);

  @override
  List<Object> get props => [
    id,
    name,
    location,
    type,
    capacity,
    workHours,
    freeMinutes,
  ];
}
