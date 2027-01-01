import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

import '../helpers/app_robot.dart';
import '../helpers/car_parks.dart';
import '../helpers/fake_parking_repository.dart';

void main() {
  group('UcuzParkApp', () {
    testWidgets('starts on the search screen in English', (tester) async {
      await tester.startApp();

      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.text('Cheapest parking in Istanbul'), findsOneWidget);
    });

    testWidgets('uses Turkish when the phone does', (tester) async {
      await tester.startApp(language: 'tr');

      expect(find.text("İstanbul'un en ucuz otoparkları"), findsOneWidget);
    });

    testWidgets('falls back to Turkish for other languages', (tester) async {
      await tester.startApp(language: 'de');

      expect(find.text("İstanbul'un en ucuz otoparkları"), findsOneWidget);
    });

    for (final address in [
      '/unknown',
      '/results',
      '/results/7',
      '/results/99999999999999999999?lat=41&lng=29&stay=60&radius=km1',
    ]) {
      testWidgets('starts on the search screen for $address', (tester) async {
        tester.platformDispatcher.defaultRouteNameTestValue = address;
        await tester.startApp();

        expect(find.byType(SearchPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('starts on the page of a valid address, with the pages below '
        'it', (tester) async {
      tester.platformDispatcher.defaultRouteNameTestValue =
          '/results/7?lat=41&lng=29&stay=60&radius=500';
      final parking = FakeParkingRepository(options: [testOption()]);
      await tester.startApp(parkingRepository: parking);
      expect(find.byType(CarParkPage), findsOneWidget);
      expect(parking.searches.single.visit.stay, const Duration(hours: 1));

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ResultsPage), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.text('Place chosen on the map'), findsOneWidget);
      expect(find.text('1 hour'), findsOneWidget);
    });

    testWidgets('shows results for a later arrival', (tester) async {
      final arrival = DateTime.now().toUtc().add(const Duration(hours: 5));
      tester.platformDispatcher.defaultRouteNameTestValue =
          '/results?lat=41&lng=29&arrival=${arrival.toIso8601String()}';
      final parking = FakeParkingRepository(options: [testOption()]);
      await tester.startApp(parkingRepository: parking);

      expect(parking.searches.single.visit.arrival, arrival);
      expect(find.textContaining('Arrival: To'), findsOneWidget);
      expect(find.textContaining('those of now'), findsOneWidget);
    });

    testWidgets('keeps the other choices when the destination is not valid', (
      tester,
    ) async {
      tester.platformDispatcher.defaultRouteNameTestValue =
          '/results?lat=0&lng=0&stay=60&radius=500';
      await tester.startApp();

      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.text('1 hour'), findsOneWidget);
    });

    testWidgets('opens a page only once when it is tapped twice', (
      tester,
    ) async {
      tester.platformDispatcher.defaultRouteNameTestValue =
          '/?lat=41&lng=29&stay=60&radius=500';
      final parking = FakeParkingRepository(options: [testOption()]);
      await tester.startApp(parkingRepository: parking);

      await tester.tap(find.text('Find parking'));
      await tester.tap(find.text('Find parking'));
      await tester.pumpAndSettle();
      expect(find.byType(ResultsPage), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SearchPage), findsOneWidget);
    });

    for (final brightness in Brightness.values) {
      testWidgets('follows the ${brightness.name} system theme', (
        tester,
      ) async {
        await tester.startApp(brightness: brightness);

        final context = tester.element(find.byType(SearchPage));
        expect(Theme.of(context).brightness, brightness);
      });
    }
  });
}
