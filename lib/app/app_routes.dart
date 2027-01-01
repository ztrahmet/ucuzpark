import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';

/// The addresses of all pages.
///
/// An address contains everything that its page needs. So a page can be
/// restored after the phone has closed the app in the background.
abstract final class AppRoutes {
  static const search = '/';
  static const about = '/about';
  static const destination = '/destination';
  static const destinationMap = '/destination/map';
  static const results = '/results';

  /// At most 9 digits, so that the id is always a valid int.
  static const carPark = '/results/:$carParkId(\\d{1,9})';

  static const carParkId = 'carParkId';

  static String searchFor(Destination destination) {
    return _address(search, _writeDestination(destination));
  }

  static String resultsFor(ParkingSearch search) {
    return _address(results, _writeSearch(search));
  }

  static String carParkFor(int id, ParkingSearch search) {
    return _address('$results/$id', _writeSearch(search));
  }

  /// Returns null if [address] has no valid destination in Istanbul.
  static Destination? readDestination(Uri address) {
    final query = address.queryParameters;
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

  /// Returns null if [address] has no valid search.
  static ParkingSearch? readSearch(Uri address) {
    final query = address.queryParameters;
    final destination = readDestination(address);
    final stay = Visit.stays
        .where((stay) => '${stay.inMinutes}' == query['stay'])
        .firstOrNull;
    final radius = SearchRadius.values.asNameMap()[query['radius']];
    if (destination == null || stay == null || radius == null) return null;

    return ParkingSearch(
      destination: destination,
      visit: Visit(stay: stay),
      radius: radius,
    );
  }

  static String _address(String path, Map<String, String> query) {
    return Uri(path: path, queryParameters: query).toString();
  }

  static Map<String, String> _writeSearch(ParkingSearch search) => {
    ..._writeDestination(search.destination),
    'stay': '${search.visit.stay.inMinutes}',
    'radius': search.radius.name,
  };

  static Map<String, String> _writeDestination(Destination destination) => {
    'lat': '${destination.location.latitude}',
    'lng': '${destination.location.longitude}',
    ...switch (destination) {
      Place(:final name, :final area) => {'name': name, 'area': area},
      CurrentLocation(:final foundAt) => {
        'foundAt': foundAt.toUtc().toIso8601String(),
      },
      MapPoint() => const {},
    },
  };
}
