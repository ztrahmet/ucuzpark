import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';
import 'package:ucuzpark/presentation/results/parking_option_card.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockParkingRepository parking;

  // The defaults of the search page.
  const search = ParkingSearch(
    destination: Place(
      name: 'Moda',
      area: 'Kadıköy',
      location: GeoPoint(41, 29),
    ),
    visit: Visit(stay: Duration(hours: 2)),
    radius: SearchRadius.km1,
  );

  setUp(() => parking = MockParkingRepository());

  /// Goes through the app until the results page has started loading.
  Future<void> openResults(
    WidgetTester tester, {
    String language = 'en',
  }) async {
    final places = MockPlaceRepository();
    when(() => places.search('Moda'))
        .thenAnswer((_) async => [search.destination as Place]);
    await tester.startApp(
      language: language,
      placeRepository: places,
      parkingRepository: parking,
    );

    await tester.scrollUntilVisible(find.byIcon(Icons.search), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Moda');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.text('Kadıköy'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
  }

  Future<void> openLoadedResults(
    WidgetTester tester,
    List<ParkingOption> options, {
    String language = 'en',
  }) async {
    when(() => parking.findParking(search))
        .thenAnswer((_) => Stream.value(options));
    await openResults(tester, language: language);
    await tester.pumpAndSettle();
  }

  testWidgets('the search needs a destination first', (tester) async {
    await tester.startApp();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  group('ResultsPage', () {
    testWidgets('shows that it is loading, first without and then with data', (
      tester,
    ) async {
      final answer = StreamController<List<ParkingOption>>();
      when(() => parking.findParking(search)).thenAnswer((_) => answer.stream);

      await openResults(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      answer.add([testOption()]);
      await tester.pump();
      await tester.pump();
      expect(find.byType(ParkingOptionCard), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      unawaited(answer.close());
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('lists car parks in the given order', (tester) async {
      await openLoadedResults(tester, [
        testOption(id: 1, kurus: 0),
        testOption(id: 2, meters: 1240, freeSpaces: 12),
      ]);

      expect(
        tester
            .widgetList<ParkingOptionCard>(find.byType(ParkingOptionCard))
            .map((card) => card.option.carPark.id),
        [1, 2],
      );
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('₺170'), findsOneWidget);
      expect(find.text('1.2 km'), findsOneWidget);
      expect(find.text('12 of 100 spaces free'), findsOneWidget);
      expect(
        find.textContaining('Estimated total price for 2 hours'),
        findsOneWidget,
      );
      expect(find.textContaining('straight line'), findsOneWidget);
    });

    testWidgets('never shows an unknown price as 0', (tester) async {
      await openLoadedResults(tester, [
        testOption(id: 1, kurus: null),
        testOption(id: 2, kurus: null, hasDetail: false),
      ]);

      expect(find.text('Price unknown'), findsOneWidget);
      expect(find.text('Price not loaded'), findsOneWidget);
      expect(find.textContaining('₺'), findsNothing);
      expect(find.text('Free'), findsNothing);
    });

    testWidgets('warns about opening hours and free spaces', (tester) async {
      await openLoadedResults(tester, [
        testOption(
          id: 1,
          workHours: '08:00-18:00',
          openingStatus: OpeningStatus.closesDuringStay,
          freeSpaces: null,
        ),
        testOption(id: 2, freeSpaces: 0),
        testOption(
          id: 3,
          workHours: '08:00-18:00',
          openingStatus: OpeningStatus.closed,
        ),
      ]);
      expect(find.text('Full'), findsNothing);
      expect(find.textContaining('Closed now'), findsNothing);

      await tester.tap(find.text('Show full and closed car parks (2)'));
      await tester.pumpAndSettle();

      expect(
        find.text('Closes before your stay ends (08:00-18:00)'),
        findsOneWidget,
      );
      expect(find.text('Free spaces unknown'), findsOneWidget);
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Closed now (08:00-18:00)'), findsOneWidget);
    });

    testWidgets('says when all car parks are full or closed', (tester) async {
      await openLoadedResults(tester, [testOption(freeSpaces: 0)]);

      expect(find.byType(ParkingOptionCard), findsNothing);
      expect(find.textContaining('full or closed right now'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });

    testWidgets('keeps the last car park above the navigation bar', (
      tester,
    ) async {
      tester.view.padding = FakeViewPadding(
        bottom: 48 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.reset);
      await openLoadedResults(tester, [
        for (var id = 1; id <= 10; id++) testOption(id: id),
      ]);

      // The list only knows its full length after building the last card.
      await tester.dragUntilVisible(
        find.text('Test Otoparkı 10'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pumpAndSettle();

      final screen = tester.getRect(find.byType(Scaffold).last);
      final lastCard = tester.getRect(find.byType(ParkingOptionCard).last);
      expect(lastCard.bottom, lessThanOrEqualTo(screen.bottom - 48));
    });

    testWidgets('has no switch when every car park is available', (
      tester,
    ) async {
      await openLoadedResults(tester, [testOption()]);

      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('loads new free spaces when pulled down', (tester) async {
      await openLoadedResults(tester, [testOption()]);
      when(() => parking.findParking(search, refresh: true))
          .thenAnswer((_) => Stream.value([testOption(freeSpaces: 5)]));

      await tester.fling(
        find.byType(ParkingOptionCard),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('5 of 100 spaces free'), findsOneWidget);
    });

    testWidgets('can be pulled down while it loads by itself', (tester) async {
      await openLoadedResults(tester, [testOption()]);
      final automatic = StreamController<List<ParkingOption>>();
      when(() => parking.findParking(search))
          .thenAnswer((_) => automatic.stream);
      when(() => parking.findParking(search, refresh: true))
          .thenAnswer((_) => Stream.value([testOption(freeSpaces: 5)]));
      await tester.leaveAndReturn();

      await tester.fling(
        find.byType(ParkingOptionCard),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      automatic.addError(const NoConnectionException());
      await tester.pumpAndSettle();

      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.text('5 of 100 spaces free'), findsOneWidget);
    });

    testWidgets('is up to date after coming back to the app', (tester) async {
      await openLoadedResults(tester, [testOption()]);
      when(() => parking.findParking(search)).thenAnswer(
        (_) => Stream.value([
          testOption(
            freeSpaces: 5,
            workHours: '08:00-18:00',
            openingStatus: OpeningStatus.closesDuringStay,
          ),
        ]),
      );

      await tester.leaveAndReturn();

      expect(find.text('5 of 100 spaces free'), findsOneWidget);
      expect(find.textContaining('Closes before'), findsOneWidget);
    });

    group('with saved data', () {
      Stream<List<ParkingOption>> offline() {
        return savedOnly([
          testOption(id: 1, areFreeSpacesOutdated: true),
        ], const NoConnectionException());
      }

      Future<void> openOffline(WidgetTester tester) async {
        when(() => parking.findParking(search)).thenAnswer((_) => offline());
        await openResults(tester);
        await tester.pumpAndSettle();
      }

      testWidgets('says why and from when it is', (tester) async {
        await openOffline(tester);

        expect(find.text('No connection'), findsOneWidget);
        expect(
          find.text('Showing saved data from Jun 15 12:00.'),
          findsOneWidget,
        );
        expect(find.text('Free spaces may be out of date.'), findsOneWidget);
        expect(find.byType(ParkingOptionCard), findsOneWidget);

        await tester.tap(find.byTooltip('Show map'));
        await tester.pumpAndSettle();
        expect(find.text('No connection'), findsOneWidget);
      });

      testWidgets('disappears once the latest data is there', (tester) async {
        await openOffline(tester);
        final answer = StreamController<List<ParkingOption>>();
        when(() => parking.findParking(search, refresh: true))
            .thenAnswer((_) => answer.stream);

        await tester.tap(find.text('Try again'));
        await tester.pump();
        final button = tester.widget<TextButton>(find.byType(TextButton));
        expect(button.onPressed, isNull);

        answer.add([testOption()]);
        unawaited(answer.close());
        await tester.pumpAndSettle();
        expect(find.text('No connection'), findsNothing);
      });

      testWidgets('stays when pulling down fails too', (tester) async {
        await openOffline(tester);
        when(() => parking.findParking(search, refresh: true))
            .thenAnswer((_) => offline());

        await tester.fling(
          find.byType(ParkingOptionCard),
          const Offset(0, 400),
          1000,
        );
        await tester.pumpAndSettle();

        expect(find.text('No connection'), findsOneWidget);
        expect(find.byType(ParkingOptionCard), findsOneWidget);
      });

      testWidgets('fits a small phone with large text', (tester) async {
        tester.useSmallPhoneWithLargeText();
        await openOffline(tester);
        await tester.tap(find.byTooltip('Show map'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('opens the car park that was tapped, and shows its newer data '
        'afterwards', (tester) async {
      await openLoadedResults(tester, [testOption()]);
      final newer = testOption(freeSpaces: 5);
      when(() => parking.findCarPark(7, search))
          .thenAnswer((_) => Stream.value(newer));
      when(() => parking.findParking(search))
          .thenAnswer((_) => Stream.value([newer]));

      await tester.tap(find.byType(ParkingOptionCard));
      await tester.pumpAndSettle();
      expect(find.byType(CarParkPage), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(CarParkPage), findsNothing);
      expect(find.text('5 of 100 spaces free'), findsOneWidget);
    });

    group('map', () {
      testWidgets('shows the same car parks as the list', (tester) async {
        await openLoadedResults(tester, [
          testOption(id: 1),
          testOption(id: 2, kurus: null),
          testOption(id: 3, freeSpaces: 0, kurus: 9000),
        ]);

        await tester.tap(find.byTooltip('Show map'));
        await tester.pumpAndSettle();

        expect(find.text('₺170'), findsOneWidget);
        expect(find.text('?'), findsOneWidget);
        expect(find.text('₺90'), findsNothing);
        final map = tester.widget<AppMap>(find.byType(AppMap));
        expect(map.radiusInMeters, search.radius.meters);
        final markers = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
        expect(
          markers.markers.last.key,
          const ValueKey(1),
          reason: 'The best car park is drawn on top',
        );
        expect(find.textContaining('OpenStreetMap'), findsOneWidget);

        await tester.tap(find.byTooltip('Show list'));
        await tester.pumpAndSettle();
        expect(find.byType(ParkingOptionCard), findsNWidgets(2));
      });

      testWidgets('stays visible above the card in landscape', (tester) async {
        tester.useSmallPhoneWithLargeText(inLandscape: true);
        await openLoadedResults(tester, [testOption(id: 1)]);
        await tester.tap(find.byTooltip('Show map'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('₺170'));
        await tester.pumpAndSettle();

        final map = tester.getSize(find.byType(AppMap));
        final card = tester.getSize(find.byType(SingleChildScrollView).last);
        expect(map.height, greaterThanOrEqualTo(card.height));
        expect(tester.takeException(), isNull);
      });

      testWidgets('shows the card of a tapped price', (tester) async {
        await openLoadedResults(tester, [testOption(id: 1)]);
        await tester.tap(find.byTooltip('Show map'));
        await tester.pumpAndSettle();
        expect(find.byType(ParkingOptionCard), findsNothing);

        await tester.tap(find.text('₺170'));
        await tester.pumpAndSettle();
        expect(find.byType(ParkingOptionCard), findsOneWidget);
        expect(find.textContaining('OpenStreetMap'), findsOneWidget);

        await tester.tapAt(const Offset(60, 200));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(ParkingOptionCard), findsNothing);
      });
    });

    testWidgets('suggests a larger distance when nothing is near', (
      tester,
    ) async {
      await openLoadedResults(tester, []);

      expect(find.text('No car park nearby'), findsOneWidget);
      expect(find.textContaining('within 1 km'), findsOneWidget);

      await tester.tap(find.text('Change search'));
      await tester.pumpAndSettle();
      expect(find.byType(SearchPage), findsOneWidget);
    });

    testWidgets('explains an error and can try again', (tester) async {
      when(() => parking.findParking(search))
          .thenAnswer((_) => Stream.error(const NoConnectionException()));
      await openResults(tester);
      await tester.pumpAndSettle();
      expect(find.text('No connection'), findsOneWidget);

      when(() => parking.findParking(search))
          .thenAnswer((_) => Stream.value([testOption()]));
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.byType(ParkingOptionCard), findsOneWidget);
    });

    for (final language in ['en', 'tr']) {
      testWidgets('fits a small phone with large $language text', (
        tester,
      ) async {
        tester.useSmallPhoneWithLargeText();
        await openLoadedResults(tester, language: language, [
          testOption(
            kurus: 125050,
            workHours: '08:00-18:00',
            openingStatus: OpeningStatus.closesDuringStay,
          ),
        ]);

        expect(find.byType(ParkingOptionCard), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
