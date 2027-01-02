import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/opening_hours.dart';

enum CarParkType { openAir, covered, onStreet, other }

/// The facts about a car park that rarely change.
class const CarPark({
  required final int id,
  required final String name,
  required final GeoPoint location,
  required final CarParkType type,
  required final int capacity,

  /// Opening hours as written by the source: "24 Saat" or "08:00-23:00".
  required final String workHours,
}) extends Equatable {
  bool get isOnStreet => type == .onStreet;

  /// Null if [workHours] cannot be read.
  OpeningHours? get openingHours => OpeningHours.tryParse(workHours);

  @override
  List<Object> get props => [id, name, location, type, capacity, workHours];
}
