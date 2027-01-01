import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/app/app_routes.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';

void main() {
  const location = GeoPoint(41.0368123, 28.9850456);
  final destinations = [
    const Place(name: 'Şişli & Çevresi?', area: '', location: location),
    const MapPoint(location),
    CurrentLocation(location, foundAt: DateTime.utc(2026, 6, 15, 9, 0, 1, 2)),
  ];

  group('AppRoutes', () {
    for (final destination in destinations) {
      test('keeps a ${destination.runtimeType} in the address', () {
        final search = ParkingSearch(
          destination: destination,
          visit: const Visit(stay: Duration(minutes: 90)),
          radius: SearchRadius.m500,
        );
        final searchPage = Uri.parse(AppRoutes.searchFor(destination));
        final resultsPage = Uri.parse(AppRoutes.resultsFor(search));
        final carParkPage = Uri.parse(AppRoutes.carParkFor(7, search));

        expect(searchPage.path, '/');
        expect(AppRoutes.readDestination(searchPage), destination);
        expect(resultsPage.path, '/results');
        expect(AppRoutes.readSearch(resultsPage), search);
        expect(carParkPage.path, '/results/7');
        expect(AppRoutes.readSearch(carParkPage), search);
      });
    }

    test('finds nothing in an incomplete or impossible address', () {
      for (final address in [
        '/',
        '/?lat=41&lng=x',
        '/?lat=NaN&lng=NaN',
        '/?lat=41&lng=Infinity',
        '/?lat=39.93&lng=32.85',
      ]) {
        expect(AppRoutes.readDestination(Uri.parse(address)), isNull);
      }
      for (final address in [
        '/results',
        '/results?lat=41&lng=29&stay=60',
        '/results?lat=41&lng=29&radius=km1',
        '/results?lat=41&lng=29&stay=60&radius=km9',
        '/results?stay=60&radius=km1',
        '/results?lat=41&lng=29&stay=-60&radius=km1',
        '/results?lat=41&lng=29&stay=999999&radius=km1',
      ]) {
        expect(AppRoutes.readSearch(Uri.parse(address)), isNull);
      }
    });
  });
}
