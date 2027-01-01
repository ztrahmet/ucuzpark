import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/app_routes.dart';

void main() {
  const location = GeoPoint(41.0368123, 28.9850456);
  final time = DateTime.utc(2026, 6, 15, 9, 0, 1, 2);
  final destinations = [
    null,
    const Place(name: 'Şişli & Çevresi?', area: '', location: location),
    const MapPoint(location),
    CurrentLocation(location, foundAt: time),
  ];

  SearchChoices read(String address) {
    return SearchChoices.fromAddress(Uri.parse(address));
  }

  group('SearchChoices', () {
    for (final destination in destinations) {
      final name = destination?.runtimeType ?? 'missing destination';
      test('are the same after a trip through an address, with a $name', () {
        for (final arrival in [null, time]) {
          final choices = SearchChoices(
            destination: destination,
            visit: Visit(stay: const Duration(minutes: 30), arrival: arrival),
            radiusInMeters: 500,
          );
          final address = choices.addressOf(AppRoutes.carPark(7));

          expect(address.path, '/results/7');
          expect(read('$address'), choices);
        }
      });
    }

    test('use the default for what is missing or not valid', () {
      const defaults = SearchChoices();
      for (final address in [
        '/',
        '/?stay=-60&radius=km1&arrival=soon',
        '/?stay=999999&radius=-1',
        '/?lat=41',
        '/?lat=41&lng=x',
        '/?lat=NaN&lng=NaN',
        '/?lat=41&lng=Infinity',
        '/?lat=39.93&lng=32.85',
      ]) {
        expect(read(address), defaults, reason: address);
      }
      expect(Visit.stays, contains(defaults.visit.stay));
      expect(ParkingSearch.radii, contains(defaults.radiusInMeters));
    });

    test('keep what is valid', () {
      final choices = read('/?lat=x&lng=29&stay=60&radius=9');

      expect(choices.visit.stay, const Duration(hours: 1));
      expect(choices.destination, isNull);
    });

    test('become a search once there is a destination', () {
      const choices = SearchChoices(radiusInMeters: 500);
      expect(choices.search, isNull);

      final search = choices
          .copyWith(destination: const MapPoint(location))
          .search!;
      expect(search.radiusInMeters, 500);
      expect(SearchChoices.of(search).search, search);
    });
  });
}
