import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Where the user wants to go.
sealed class Destination extends Equatable {
  const Destination(this.location);

  final GeoPoint location;
}

/// Where the phone was at a certain time.
final class CurrentLocation extends Destination {
  const CurrentLocation(super.location, {required this.foundAt});

  /// The phone may be in another part of the city by then. This is more than 10
  /// minutes, because Android renews approximate positions only that often.
  static const _maxAge = Duration(minutes: 15);

  final DateTime foundAt;

  bool isOutdated({required DateTime now}) {
    return now.difference(foundAt).abs() > _maxAge;
  }

  @override
  List<Object> get props => [location, foundAt];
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
