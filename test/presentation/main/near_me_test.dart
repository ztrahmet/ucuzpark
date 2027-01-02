import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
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
  const there = GeoPoint(41.05, 29.01);

  GeoPoint? shownPhone(WidgetTester tester) =>
      tester.widget<ParkingMap>(find.byType(ParkingMap)).content.phone;

  Future<void> aMinuteLater(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 1));
    await tester.settle();
  }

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
      expect(shownPhone(tester), here.location);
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

    testWidgets('moves on the map every minute', (tester) async {
      location.allowed = here;
      await start(tester);
      expect(shownPhone(tester), here.location);

      location.allowed = CurrentLocation(there, foundAt: testTime);
      await aMinuteLater(tester);
      expect(shownPhone(tester), there);
    });
  });

  group('results near the phone', () {
    /// The results for the place where the phone was 11 minutes ago.
    Future<FakeMapCanvas> startLater(
      WidgetTester tester, {
      String pages = '/results',
      Duration age = const Duration(minutes: 11),
    }) {
      final foundAt = testTime.subtract(age).toIso8601String();
      return start(tester, address: '$pages?lat=41&lng=29&foundAt=$foundAt');
    }

    Destination destination() => parking.lastSearch.destination;

    // Android only asks a few times, so each question needs a tap.
    tearDown(() => verifyNever(location.findCurrentLocation));

    testWidgets('are renewed after Android has closed the app', (tester) async {
      await startLater(tester);
      location.allowed = here;
      await tester.restartAndRestore();
      await tester.settle();

      expect(destination(), here);
      expect(shownPhone(tester), here.location);
    });

    testWidgets('are renewed when the user returns', (tester) async {
      await startLater(tester);
      location.allowed = here;
      await tester.leaveAndReturn();

      expect(destination(), here);
    });

    testWidgets('are renewed while they stay open', (tester) async {
      await startLater(tester);
      location.allowed = here;
      await aMinuteLater(tester);

      expect(destination(), here);
    });

    testWidgets('are renewed on the way back from a car park', (tester) async {
      await startLater(tester, pages: '/results/7');
      location.allowed = here;
      await tester.leaveAndReturn();
      // Another place would close the page.
      expect(find.byType(CarParkPage), findsOneWidget);

      await tester.pressBack();
      await tester.settle();
      expect(destination(), here);
    });

    testWidgets('are renewed while the user changes the time', (tester) async {
      final finding = Completer<CurrentLocation>();
      await startLater(tester);
      location.finding = finding.future;
      await tester.leaveAndReturn();
      await tester.slideRuler(4);

      finding.complete(here);
      await tester.settle();
      expect(destination(), here);
      expect(parking.lastSearch.visit.stay, const Duration(hours: 3));
    });

    testWidgets('stay for 10 minutes, wherever the phone is', (tester) async {
      await startLater(tester, age: const Duration(minutes: 10));
      final before = destination();
      location.allowed = here;
      await aMinuteLater(tester);

      expect(destination(), before);
      expect(shownPhone(tester), here.location);
    });

    testWidgets('do not move when the phone hardly has', (tester) async {
      final map = await startLater(tester);
      await tester.dragFrom(const Offset(60, 200), const Offset(70, 80));
      await tester.settle();
      const old = GeoPoint(41, 29);
      final before = map.positionOf(old);
      location.allowed = CurrentLocation(
        old.moved(north: 150),
        foundAt: testTime,
      );
      await aMinuteLater(tester);

      // Only the time is new.
      expect(destination(), CurrentLocation(old, foundAt: testTime));
      expect(map.positionOf(old), before);
    });

    testWidgets('say that they are old when the phone cannot be found', (
      tester,
    ) async {
      await startLater(tester, age: const Duration(minutes: 16));
      expect(find.text('Near me (old position)'), findsOneWidget);

      location.allowed = here;
      await tester.leaveAndReturn();
      expect(find.text('Near me'), findsOneWidget);
    });

    testWidgets('are not touched for another destination', (tester) async {
      await start(tester, address: modaResults);
      location.allowed = here;
      await tester.leaveAndReturn();

      expect(destination(), isA<Place>());
    });
  });
}
