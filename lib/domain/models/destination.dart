import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Where the user wants to go.
sealed class const Destination(final GeoPoint location) extends Equatable;

/// Where the phone was at a certain time.
final class const CurrentLocation(
  super.location, {
  required final DateTime foundAt,

  /// Whether the user only allows a rough position. It can be some kilometers
  /// away.
  final bool isApproximate = false,
}) extends Destination {
  /// The phone may be in another part of the city by then. This is more than 10
  /// minutes, because Android renews approximate positions only that often.
  static const _maxAge = Duration(minutes: 15);

  bool isOutdated({required DateTime now}) {
    return now.difference(foundAt).abs() > _maxAge;
  }

  @override
  List<Object> get props => [location, foundAt, isApproximate];
}

/// A point the user tapped on the map.
final class const MapPoint(super.location) extends Destination {
  @override
  List<Object> get props => [location];
}

/// A place found by its name.
final class const Place({
  required final String name,

  /// Street, neighbourhood and district, to tell places with the same name
  /// apart. May be empty.
  required final String area,

  required GeoPoint location,
}) extends Destination {
  this : super(location);

  @override
  List<Object> get props => [name, area, location];
}
