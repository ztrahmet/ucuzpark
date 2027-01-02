import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/navigation/app_address.dart';

void main() {
  const point = GeoPoint(41.0375, 28.985);
  const start = AppAddress();

  AppAddress parse(String address) => AppAddress.parse(Uri.parse(address));

  group('AppAddress', () {
    const place = Place(name: 'Kız Kulesi & çay', area: '', location: point);

    test('is the same after writing and reading it', () {
      final foundAt = DateTime.utc(2026, 6, 15, 9);
      for (final destination in [
        place,
        CurrentLocation(point, foundAt: foundAt),
        CurrentLocation(point, foundAt: foundAt, isApproximate: true),
        const MapPoint(point),
      ]) {
        final address = start
            .goTo(destination)
            .openCarPark(3068)
            .open(AppPage.settings)
            .open(AppPage.about)
            .change(
              visit: Visit(
                stay: const Duration(minutes: 15),
                arrival: DateTime.utc(2026, 6, 15, 12, 15),
              ),
              radiusInMeters: 3000,
              order: ResultOrder.nearest,
            );

        expect(AppAddress.parse(address.toUri()), address);
      }
    });

    test('leaves out what is not valid', () {
      expect(parse('/results').pages, [AppPage.home]);
      expect(parse('/results?lat=52.5&lng=13.4').pages, [AppPage.home]);
      expect(parse('/about').pages, [AppPage.home]);
      expect(parse('/unknown/settings').pages, [AppPage.home]);
      expect(parse('/settings/7').pages, [AppPage.home, AppPage.settings]);
      expect(parse('/?stay=7&radius=9&order=best&arrival=x'), start);
    });

    test('opens a car park without a destination', () {
      final address = parse('/7?lat=41&lng=29');

      expect(address.pages, [AppPage.home, AppPage.carPark]);
      expect(address.carParkId, 7);
      expect(address.destination, isNull);
    });

    test('opens a page only above those that lead to it', () {
      final results = start.goTo(const MapPoint(point));
      final about = results.open(AppPage.settings).open(AppPage.about);

      expect(about.open(AppPage.settings), results.open(AppPage.settings));
      expect(about.open(AppPage.search), results.open(AppPage.search));
      expect(about.openCarPark(7), results.openCarPark(7));
      expect(results.openCarPark(8).openCarPark(7), results.openCarPark(7));
      expect(start.openCarPark(8).openCarPark(7), start.openCarPark(7));
      expect(start.open(AppPage.language), start);
    });

    test('goes back page by page', () {
      final results = start.goTo(const MapPoint(point));
      final carPark = results.openCarPark(7);

      expect(carPark.open(AppPage.search).below, carPark);
      expect(carPark.below, results);
      expect(results.below, start);
      expect(start.below, isNull);
    });

    test('keeps the choices for a new destination', () {
      final address = start
          .goTo(const MapPoint(point))
          .change(radiusInMeters: 500)
          .openCarPark(7)
          .open(AppPage.search);

      expect(address.start, start.change(radiusInMeters: 500));
      expect(address.goTo(place).pages, [AppPage.home, AppPage.results]);
    });

    test('becomes a search with the settings of the user', () {
      const settings = Settings(
        usualStay: Duration(hours: 4),
        usesParkAndRide: true,
      );
      final address = start.goTo(const MapPoint(point));

      expect(start.search(settings), isNull);
      expect(
        address.search(settings),
        const ParkingSearch(
          destination: MapPoint(point),
          visit: Visit(stay: Duration(hours: 4)),
          radiusInMeters: 1000,
          usesParkAndRide: true,
        ),
      );
      final changed = address.change(
        visit: const Visit(stay: Duration(hours: 1)),
      );
      expect(changed.search(settings)!.visit.stay, const Duration(hours: 1));
    });
  });
}
