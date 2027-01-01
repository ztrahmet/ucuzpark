import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/destination/destination_map_page.dart';
import 'package:ucuzpark/presentation/destination/destination_page.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockPlaceRepository places;

  const moda = Place(
    name: 'Moda',
    area: 'Caferağa, Kadıköy',
    location: GeoPoint(40.98, 29.02),
  );

  setUp(() => places = MockPlaceRepository());

  /// Opens the destination page and types [text].
  Future<void> searchFor(WidgetTester tester, String text) async {
    await tester.tap(find.text('Choose a destination'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  group('choosing a destination', () {
    testWidgets('puts the chosen place on the search page', (tester) async {
      when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
      await tester.startApp(placeRepository: places);

      await searchFor(tester, 'Moda');
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);
      await tester.tap(find.text('Caferağa, Kadıköy'));
      await tester.pumpAndSettle();

      expect(find.byType(DestinationPage), findsNothing);
      expect(find.text('Moda'), findsOneWidget);
    });

    for (final inLandscape in [false, true]) {
      final direction = inLandscape ? 'landscape' : 'portrait';
      testWidgets('leaves room for the places in $direction, with the keyboard '
          'and large text', (tester) async {
        when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
        tester
          ..useSmallPhoneWithLargeText(inLandscape: inLandscape)
          ..view.viewInsets = const FakeViewPadding(bottom: 200);
        await tester.pumpPage(const DestinationPage(), placeRepository: places);
        await tester.enterText(find.byType(TextField), 'Moda');
        await tester.pumpAndSettle(const Duration(milliseconds: 400));

        final place = find.text('Caferağa, Kadıköy');
        await tester.dragUntilVisible(
          place,
          find.byType(CustomScrollView),
          const Offset(0, -60),
        );
        await tester.pumpAndSettle();

        expect(place.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('keeps the credit above the navigation bar', (tester) async {
      when(() => places.search('Moda')).thenAnswer(
        (_) async => [
          for (var i = 1; i <= 15; i++)
            Place(name: 'Moda $i', area: '', location: moda.location),
        ],
      );
      tester.view.padding = FakeViewPadding(
        bottom: 48 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.reset);
      await tester.startApp(placeRepository: places);
      await searchFor(tester, 'Moda');

      await tester.fling(find.text('Moda 2'), const Offset(0, -2000), 5000);
      await tester.pumpAndSettle();

      final screen = tester.getRect(find.byType(DestinationPage));
      final credit = tester.getRect(find.textContaining('OpenStreetMap'));
      expect(credit.bottom, lessThanOrEqualTo(screen.bottom - 48));
    });

    testWidgets('keeps the stay and the radius', (tester) async {
      when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
      await tester.startApp(placeRepository: places);
      await tester.scrollTo(find.byType(Slider).first);
      await tester.dragSlider(ofStay: true, by: 800);
      await tester.pumpAndSettle();
      await tester.scrollTo(find.byType(Slider).last);
      await tester.dragSlider(ofStay: false, by: -800);
      await tester.pumpAndSettle();

      await searchFor(tester, 'Moda');
      await tester.tap(find.text('Caferağa, Kadıköy'));
      await tester.pumpAndSettle();

      expect(find.text('24 hours'), findsOneWidget);
      expect(find.text('500 m'), findsOneWidget);
    });

    testWidgets('says when nothing was found', (tester) async {
      when(() => places.search('Moda')).thenAnswer((_) async => []);
      await tester.startApp(placeRepository: places);

      await searchFor(tester, 'Moda');

      expect(find.text('No place found'), findsOneWidget);
    });

    testWidgets('can try again after an error', (tester) async {
      when(() => places.search('Moda'))
          .thenThrow(const NoConnectionException());
      await tester.startApp(placeRepository: places);
      await searchFor(tester, 'Moda');
      expect(find.text('No connection'), findsOneWidget);

      when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));

      expect(find.text('Caferağa, Kadıköy'), findsOneWidget);
    });

    testWidgets('can be cleared', (tester) async {
      when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
      await tester.startApp(placeRepository: places);
      await searchFor(tester, 'Moda');

      await tester.tap(find.byTooltip('Clear text'));
      await tester.pumpAndSettle();

      expect(find.text('Moda'), findsNothing);
      expect(find.textContaining('at least 3 letters'), findsOneWidget);
    });
  });

  group('recent destinations', () {
    testWidgets('are offered again, also without a connection', (tester) async {
      when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
      await tester.startApp(placeRepository: places);
      await searchFor(tester, 'Moda');
      await tester.tap(find.text('Caferağa, Kadıköy'));
      await tester.pumpAndSettle();
      expect(places.recent, [moda]);

      await tester.tap(find.text('Moda'));
      await tester.pumpAndSettle();
      expect(find.text('Recent destinations'), findsOneWidget);
      await tester.tap(find.text('Caferağa, Kadıköy'));
      await tester.pumpAndSettle();

      expect(find.byType(DestinationPage), findsNothing);
      expect(find.text('Moda'), findsOneWidget);
      verify(() => places.search(any())).called(1);
    });

    testWidgets('can be forgotten', (tester) async {
      const taksim = Place(
        name: 'Taksim',
        area: '',
        location: GeoPoint(41.03, 28.98),
      );
      places.recent = [moda, taksim];
      await tester.pumpPage(const DestinationPage(), placeRepository: places);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Forget Moda'));
      await tester.pumpAndSettle();
      expect(find.text('Moda'), findsNothing);
      expect(find.text('Taksim'), findsOneWidget);

      await tester.tap(find.text('Forget all'));
      await tester.pumpAndSettle();
      expect(find.text('Recent destinations'), findsNothing);
      expect(places.recent, isEmpty);
    });
  });

  group('using the current location', () {
    late MockLocationService location;

    CurrentLocation found({Duration age = Duration.zero}) {
      return CurrentLocation(
        const GeoPoint(41, 29),
        foundAt: DateTime.now().subtract(age),
      );
    }

    setUp(() => location = MockLocationService());

    Future<void> useMyLocation(WidgetTester tester) async {
      await tester.startApp(locationService: location);
      await tester.tap(find.text('Choose a destination'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use my location'));
      await tester.pumpAndSettle();
    }

    testWidgets('puts it on the search page', (tester) async {
      when(location.findCurrentLocation).thenAnswer((_) async => found());

      await useMyLocation(tester);

      expect(find.byType(DestinationPage), findsNothing);
      expect(find.text('My location'), findsOneWidget);
    });

    testWidgets('forgets it when the user returns much later', (tester) async {
      when(location.findCurrentLocation)
          .thenAnswer((_) async => found(age: const Duration(minutes: 14)));
      await useMyLocation(tester);
      await tester.leaveAndReturn();
      expect(find.text('My location'), findsOneWidget);

      when(location.findCurrentLocation)
          .thenAnswer((_) async => found(age: const Duration(minutes: 16)));
      await tester.tap(find.text('My location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use my location'));
      await tester.pumpAndSettle();
      await tester.leaveAndReturn();
      expect(find.text('Choose a destination'), findsOneWidget);
    });

    testWidgets('does not search near a location that became outdated', (
      tester,
    ) async {
      const almostOutdated = Duration(minutes: 14, seconds: 58);
      when(location.findCurrentLocation)
          .thenAnswer((_) async => found(age: almostOutdated));
      await useMyLocation(tester);
      expect(find.text('My location'), findsOneWidget);

      // The page uses the real clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2100)),
      );
      await tester.tap(find.text('Find parking'));
      await tester.pumpAndSettle();

      expect(find.byType(ResultsPage), findsNothing);
      expect(find.text('Choose a destination'), findsOneWidget);
    });

    group('is cancelled', () {
      late Completer<CurrentLocation> answer;

      Future<void> startSearching(WidgetTester tester) async {
        // Not in setUp, because that ignores the fake clock of the test.
        answer = Completer();
        when(location.findCurrentLocation).thenAnswer((_) => answer.future);
        when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
        await tester.startApp(
          locationService: location,
          placeRepository: places,
        );
        await tester.tap(find.text('Choose a destination'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Use my location'));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      }

      testWidgets('by opening the map', (tester) async {
        await startSearching(tester);
        await tester.tap(find.text('Choose on the map'));
        await tester.pumpAndSettle();

        answer.complete(found());
        await tester.pumpAndSettle();

        expect(find.byType(DestinationMapPage), findsOneWidget);
      });

      testWidgets('by typing a place', (tester) async {
        await startSearching(tester);
        await tester.enterText(find.byType(TextField), 'Moda');
        await tester.pumpAndSettle(const Duration(milliseconds: 400));

        answer.complete(found());
        await tester.pumpAndSettle();

        expect(find.byType(DestinationPage), findsOneWidget);
        expect(find.text('Caferağa, Kadıköy'), findsOneWidget);
      });
    });

    testWidgets('keeps the text search usable without permission', (
      tester,
    ) async {
      when(location.findCurrentLocation)
          .thenThrow(const LocationException(LocationProblem.denied));

      await useMyLocation(tester);

      expect(find.textContaining('no permission'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('says when the phone is not in Istanbul', (tester) async {
      when(location.findCurrentLocation)
          .thenThrow(const LocationException(LocationProblem.outsideIstanbul));

      await useMyLocation(tester);

      expect(find.textContaining('not in Istanbul'), findsOneWidget);
      expect(find.byType(DestinationPage), findsOneWidget);
    });

    testWidgets('offers the settings when Android does not ask again', (
      tester,
    ) async {
      when(location.findCurrentLocation)
          .thenThrow(const LocationException(LocationProblem.deniedForever));
      when(location.openAppSettings).thenAnswer((_) async {});

      await useMyLocation(tester);
      await tester.tap(find.text('Settings'));

      verify(location.openAppSettings).called(1);
    });

    testWidgets('offers the settings when location is turned off', (
      tester,
    ) async {
      when(location.findCurrentLocation)
          .thenThrow(const LocationException(LocationProblem.turnedOff));
      when(location.openLocationSettings).thenAnswer((_) async {});

      await useMyLocation(tester);
      expect(find.textContaining('turned off'), findsOneWidget);
      await tester.tap(find.text('Settings'));

      verify(location.openLocationSettings).called(1);
    });
  });

  testWidgets('a place outside Istanbul cannot be chosen', (tester) async {
    await tester.pumpPage(const DestinationMapPage());
    await tester.pumpAndSettle();
    MapController.of(tester.element(find.byType(TileLayer)))
        .move(const LatLng(Istanbul.south, 29), 12);
    await tester.pumpAndSettle();
    final center = tester.getCenter(find.byType(AppMap));

    await tester.tapAt(center + const Offset(0, 50));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.location_pin), findsNothing);

    await tester.tapAt(center - const Offset(0, 50));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.location_pin), findsOneWidget);
  });

  testWidgets('a destination can be tapped on the map', (tester) async {
    await tester.startApp();
    await tester.scrollTo(find.byType(Slider).first);
    await tester.dragSlider(ofStay: true, by: 800);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a destination'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose on the map'));
    await tester.pumpAndSettle();
    final confirm = find.widgetWithText(FilledButton, 'Use this place');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.tapAt(tester.getCenter(find.byType(AppMap)));
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.byIcon(Icons.location_pin), findsOneWidget);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.byType(DestinationPage), findsNothing);
    expect(find.text('Place chosen on the map'), findsOneWidget);
    expect(find.text('24 hours'), findsOneWidget);
  });

  group('the arrival time', () {
    testWidgets('can be chosen, and set back to now', (tester) async {
      await tester.startApp();
      expect(find.text('Now'), findsOneWidget);
      expect(find.textContaining('Until: '), findsOneWidget);

      await tester.tap(find.text('Now'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Switch to text input mode'));
      await tester.pumpAndSettle();
      final later = toIstanbulClock(
        DateTime.now().add(const Duration(hours: 3)),
      );
      final hour = '${later.hour}'.padLeft(2, '0');
      await tester.enterText(find.byType(TextField).first, hour);
      await tester.enterText(find.byType(TextField).last, '00');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Now'), findsNothing);
      expect(
        find.textContaining(RegExp('^(Today|Tomorrow) $hour:00\$')),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Now'));
      await tester.pumpAndSettle();
      expect(find.text('Now'), findsOneWidget);
    });

    testWidgets('does not change with the stay', (tester) async {
      final arrival = DateTime.now().toUtc().add(const Duration(hours: 5));
      tester.platformDispatcher.defaultRouteNameTestValue =
          '/?arrival=${arrival.toIso8601String()}&stay=60';
      await tester.startApp();
      expect(find.text('Now'), findsNothing);

      await tester.scrollTo(find.byType(Slider).first);
      await tester.dragSlider(ofStay: true, by: 800);
      await tester.pumpAndSettle();

      expect(find.text('24 hours'), findsOneWidget);
      expect(find.text('Now'), findsNothing);
    });
  });

  testWidgets('the slider goes from 15 minutes to 24 hours', (tester) async {
    await tester.startApp();
    await tester.scrollTo(find.byType(Slider).first);
    expect(find.text('2 hours'), findsOneWidget);

    await tester.dragSlider(ofStay: true, by: -800);
    await tester.pumpAndSettle();
    expect(find.text('15 min'), findsOneWidget);

    await tester.dragSlider(ofStay: true, by: 1600);
    await tester.pumpAndSettle();
    expect(find.text('24 hours'), findsOneWidget);
  });

  for (final language in ['en', 'tr']) {
    testWidgets('fits a small phone with large $language text', (tester) async {
      tester.useSmallPhoneWithLargeText();
      await tester.startApp(language: language);

      await tester.scrollUntilVisible(find.text('1 km'), 200);
      expect(tester.takeException(), isNull);
    });
  }
}
