import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';

/// The paths of all pages. A page is always on top of the one before the last
/// slash.
abstract final class AppRoutes {
  static const search = '/';
  static const about = '/about';
  static const destination = '/destination';
  static const destinationMap = '/destination/map';
  static const results = '/results';

  static String carPark(int id) => '$results/$id';
}

extension Navigation on BuildContext {
  /// Shows the page at [path]. The [choices] become part of its address and of
  /// the pages below it.
  void goTo(String path, SearchChoices choices) {
    go(choices.addressOf(path).toString());
  }
}

/// What the user has chosen on the way to a search.
///
/// It is only kept in the address of the pages. So they all show the same, and
/// it is still there after the phone has closed the app in the background.
class SearchChoices extends Equatable {
  const SearchChoices({
    this.destination,
    this.visit = const Visit(stay: Duration(hours: 2)),
    this.radiusInMeters = 1000,
  });

  SearchChoices.of(ParkingSearch search)
    : this(
        destination: search.destination,
        visit: search.visit,
        radiusInMeters: search.radiusInMeters,
      );

  /// Reads an [address] and leaves out what is missing or not valid.
  factory SearchChoices.fromAddress(Uri address) {
    final query = address.queryParameters;
    const defaults = SearchChoices();
    final stay = Visit.stays
        .where((stay) => '${stay.inMinutes}' == query['stay'])
        .firstOrNull;
    final radius = ParkingSearch.radii
        .where((radius) => '$radius' == query['radius'])
        .firstOrNull;

    return SearchChoices(
      destination: _readDestination(query),
      visit: Visit(
        stay: stay ?? defaults.visit.stay,
        arrival: DateTime.tryParse(query['arrival'] ?? ''),
      ),
      radiusInMeters: radius ?? defaults.radiusInMeters,
    );
  }

  /// Null until the user has chosen one.
  final Destination? destination;

  final Visit visit;
  final int radiusInMeters;

  /// Null without a destination.
  ParkingSearch? get search {
    final destination = this.destination;
    if (destination == null) return null;
    return ParkingSearch(
      destination: destination,
      visit: visit,
      radiusInMeters: radiusInMeters,
    );
  }

  SearchChoices copyWith({
    Destination? destination,
    Visit? visit,
    int? radiusInMeters,
  }) {
    return SearchChoices(
      destination: destination ?? this.destination,
      visit: visit ?? this.visit,
      radiusInMeters: radiusInMeters ?? this.radiusInMeters,
    );
  }

  Uri addressOf(String path) {
    return Uri(
      path: path,
      queryParameters: {
        if (destination case final destination?)
          ..._writeDestination(destination),
        'stay': '${visit.stay.inMinutes}',
        if (visit.arrival case final arrival?) 'arrival': _writeTime(arrival),
        'radius': '$radiusInMeters',
      },
    );
  }

  static Destination? _readDestination(Map<String, String> query) {
    final latitude = double.tryParse(query['lat'] ?? '');
    final longitude = double.tryParse(query['lng'] ?? '');
    if (latitude == null || longitude == null) return null;

    final location = GeoPoint(latitude, longitude);
    if (!Istanbul.contains(location)) return null;

    if (query case {'name': final name, 'area': final area}) {
      return Place(name: name, area: area, location: location);
    }
    if (DateTime.tryParse(query['foundAt'] ?? '') case final foundAt?) {
      return CurrentLocation(location, foundAt: foundAt);
    }
    return MapPoint(location);
  }

  static Map<String, String> _writeDestination(Destination destination) => {
    'lat': '${destination.location.latitude}',
    'lng': '${destination.location.longitude}',
    ...switch (destination) {
      Place(:final name, :final area) => {'name': name, 'area': area},
      CurrentLocation(:final foundAt) => {'foundAt': _writeTime(foundAt)},
      MapPoint() => const {},
    },
  };

  static String _writeTime(DateTime time) => time.toUtc().toIso8601String();

  @override
  List<Object?> get props => [destination, visit, radiusInMeters];
}
