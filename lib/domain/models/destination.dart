import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Where the user wants to go.
sealed class Destination extends Equatable {
  const Destination(this.location);

  final GeoPoint location;
}

/// Where the phone is now.
final class CurrentLocation extends Destination {
  const CurrentLocation(super.location);

  @override
  List<Object> get props => [location];
}

/// A point the user tapped on the map.
final class MapPoint extends Destination {
  const MapPoint(super.location);

  @override
  List<Object> get props => [location];
}

/// A place found by its name.
final class Place extends Destination {
  const Place({
    required this.name,
    required this.area,
    required GeoPoint location,
  }) : super(location);

  final String name;

  /// Street, neighbourhood and district, to tell places with the same name
  /// apart. May be empty.
  final String area;

  @override
  List<Object> get props => [name, area, location];
}
