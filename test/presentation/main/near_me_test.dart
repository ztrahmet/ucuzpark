import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/map/parking_map.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/mocks.dart';

/// The place of the phone, on the map and as a destination.
void main() {
  const moda = Place(name: 'Moda', area: 'Kadıköy', location: GeoPoint(41, 29));

  late FakeParkingRepository parking;
  late MockPlaceRepository places;
  late MockLocationService location;

  setUp(() {
    parking = FakeParkingRepository(options: [testOption()]);
    places = MockPlaceRepository();
    location = MockLocationService();
  });

  Future<FakeMapCanvas> start(WidgetTester tester, {String address = '/'}) {
    return tester.startApp(
      address: address,
      parking: parking,
      places: places,
      location: location,
    );
  }

  final here = CurrentLocation(const GeoPoint(41.03, 28.98), foundAt: testTime);

  group('the place of the phone', () {
    testWidgets('is the center of the map without asking', (tester) async {
      location.allowed = here;
      final map = await start(tester);

      expect(map.positionOf(here.location).dx, closeTo(195, 1));
      verifyNever(location.findCurrentLocation);
    });

    testWidgets('can be the destination', (tester) async {
      final finding = Completer<CurrentLocation>();
      when(location.findCurrentLocation).thenAnswer((_) => finding.future);
      await start(tester);
      await tester.tap(find.text('Near me'));
      await tester.pump();
      expect(find.byType(Spinner), findsOneWidget);

      finding.complete(here);
      await tester.settle();
      expect(find.byType(ResultsPage), findsOneWidget);
      expect(parking.searches.single.destination, here);
      final map = tester.widget<ParkingMap>(find.byType(ParkingMap));
      expect(map.content.phone, here.location);
    });

    testWidgets('is not used after choosing something else', (tester) async {
      final finding = Completer<CurrentLocation>();
      when(location.findCurrentLocation).thenAnswer((_) => finding.future);
      places.recent = [moda];
      await start(tester);
      await tester.tap(find.text('Near me'));
      await tester.pump();
      await tester.tapText('Moda');

      finding.complete(here);
      await tester.settle();
      expect(find.text('Moda'), findsOneWidget);
      expect(parking.searches.single.destination, moda);
    });

    testWidgets('says why it is not there', (tester) async {
      for (final (problem, text) in const [
        (LocationProblem.denied, 'The app may not use your location.'),
        (LocationProblem.notFound, 'Your location could not be found.'),
        (LocationProblem.outsideIstanbul, 'You are not in Istanbul.'),
      ]) {
        when(location.findCurrentLocation)
            .thenThrow(LocationException(problem));
        await start(tester, address: '/search');
        await tester.tapText('Near me');
        expect(find.text(text).hitTestable(), findsOneWidget);

        await tester.pumpAndSettle(const Duration(seconds: 6));
        expect(find.text(text), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('says all the time that it is only approximate', (
      tester,
    ) async {
      when(location.openAppSettings).thenAnswer((_) async {});
      when(location.findCurrentLocation).thenAnswer(
        (_) async => CurrentLocation(
          here.location,
          foundAt: here.foundAt,
          isApproximate: true,
        ),
      );
      await start(tester);
      await tester.tapText('Near me');
      expect(find.text('Your location is only approximate.'), findsOneWidget);
      await tester.tap(find.text('Settings'));
      verify(location.openAppSettings).called(1);

      await tester.pumpAndSettle(const Duration(seconds: 6));
      expect(find.text('Your location is only approximate.'), findsNothing);
      expect(find.text('Near me (approximate)'), findsOneWidget);
    });

    testWidgets('offers the settings of the phone', (tester) async {
      when(location.openAppSettings).thenAnswer((_) async {});
      when(location.openLocationSettings).thenAnswer((_) async {});
      when(location.findCurrentLocation)
          .thenThrow(const LocationException(LocationProblem.deniedForever));
      await start(tester);
      await tester.tapText('Near me');
      await tester.tap(find.text('Settings'));
      verify(location.openAppSettings).called(1);

      when(location.findCurrentLocation)
          .thenThrow(const LocationException(LocationProblem.turnedOff));
      await tester.tapText('Near me');
      await tester.tap(find.text('Settings'));
      verify(location.openLocationSettings).called(1);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('is not used after going back', (tester) async {
      final finding = Completer<CurrentLocation>();
      when(location.findCurrentLocation).thenAnswer((_) => finding.future);
      await start(tester, address: modaResults.replaceFirst('?', '/search?'));
      await tester.tap(find.text('Near me').hitTestable());
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.settle();

      finding.complete(here);
      await tester.settle();
      expect(find.text('Moda'), findsOneWidget);
      expect(parking.lastSearch.destination, isA<Place>());
    });

    testWidgets('is still found again when only the time changes', (
      tester,
    ) async {
      final finding = Completer<CurrentLocation>();
      when(location.findCurrentLocation).thenAnswer((_) => finding.future);
      await start(
        tester,
        address: '/results?lat=41&lng=29&foundAt=2026-01-01T09:00:00Z',
      );
      await tester.leaveAndReturn();
      await tester.slideRuler(4);

      finding.complete(here);
      await tester.settle();
      verify(location.findCurrentLocation).called(1);
      expect(parking.lastSearch.destination, here);
    });

    testWidgets('is found again on the way back from a car park', (
      tester,
    ) async {
      when(location.findCurrentLocation).thenAnswer((_) async => here);
      await start(
        tester,
        address: '/results/7?lat=41&lng=29&foundAt=2026-01-01T09:00:00Z',
      );
      await tester.leaveAndReturn();
      verifyNever(location.findCurrentLocation);

      await tester.pressBack();
      await tester.settle();
      expect(parking.lastSearch.destination, here);
    });

    testWidgets('is found again when the user returns much later', (
      tester,
    ) async {
      when(location.findCurrentLocation).thenAnswer((_) async => here);
      await start(
        tester,
        address: '/results?lat=41&lng=29&foundAt=2026-01-01T09:00:00Z',
      );
      verifyNever(location.findCurrentLocation);

      await tester.leaveAndReturn();
      await tester.pump();
      expect(parking.lastSearch.destination, here);

      await tester.leaveAndReturn();
      verify(location.findCurrentLocation).called(1);
    });
  });
}
