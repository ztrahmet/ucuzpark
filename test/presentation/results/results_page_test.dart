import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';
import 'package:ucuzpark/presentation/results/parking_option_card.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/mocks.dart';

void main() {
  late FakeParkingRepository parking;

  // The defaults of the search page.
  const search = ParkingSearch(
    destination: Place(
      name: 'Moda',
      area: 'Kadıköy',
      location: GeoPoint(41, 29),
    ),
    visit: Visit(stay: Duration(hours: 2)),
    radiusInMeters: 1000,
  );

  setUp(() => parking = FakeParkingRepository());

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
    parking.options = options;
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
      final loading = Completer<void>();
      parking.onLoad = ({required refresh}) => loading.future;

      await openResults(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      parking.options = [testOption()];
      await tester.pump();
      await tester.pump();
      expect(find.byType(ParkingOptionCard), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      loading.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(parking.searches, {search});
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
      expect(find.textContaining('Closed when you arrive'), findsNothing);

      await tester.tap(find.text('Show full and closed car parks (2)'));
      await tester.pumpAndSettle();

      expect(
        find.text('Closes before your stay ends (08:00-18:00)'),
        findsOneWidget,
      );
      expect(find.text('Free spaces unknown'), findsOneWidget);
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Closed when you arrive (08:00-18:00)'), findsOneWidget);
    });

    testWidgets('says how much longer the price stays the same', (
      tester,
    ) async {
      parking.options = [testOption()];
      await tester.pumpPage(
        const ResultsPage(search: testSearch),
        parkingRepository: parking,
      );
      await tester.pumpAndSettle();
      expect(find.text('Same price up to 4 hours'), findsOneWidget);

      await tester.pumpPage(
        const ResultsPage(
          key: ValueKey('4 hours'),
          search: ParkingSearch(
            destination: MapPoint(GeoPoint(41, 29)),
            visit: Visit(stay: Duration(hours: 4)),
            radiusInMeters: 1000,
          ),
        ),
        parkingRepository: parking,
      );
      await tester.pumpAndSettle();
      expect(find.byType(ParkingOptionCard), findsOneWidget);
      expect(find.textContaining('Same price'), findsNothing);
    });

    testWidgets('says until when each car park is open', (tester) async {
      await openLoadedResults(tester, [
        testOption(id: 1),
        testOption(id: 2, workHours: '08:00-23:00'),
        testOption(id: 3, workHours: 'Hafta içi', openingStatus: null),
      ]);

      expect(find.text('Open 24 hours'), findsOneWidget);
      expect(find.text('Open until 23:00'), findsOneWidget);
      expect(find.text('Hafta içi'), findsOneWidget);
    });

    testWidgets('does not call on-street parking closed', (tester) async {
      await openLoadedResults(tester, [
        testOption(
          kurus: null,
          type: CarParkType.onStreet,
          workHours: '08:00-18:00',
          openingStatus: OpeningStatus.closed,
        ),
      ]);

      expect(
        find.text('Outside operating hours (08:00-18:00). Check the sign.'),
        findsOneWidget,
      );
      expect(find.text('Price unknown'), findsOneWidget);

      parking.options = [
        testOption(
          type: CarParkType.onStreet,
          workHours: '08:00-18:00',
          openingStatus: OpeningStatus.closesDuringStay,
        ),
      ];
      await tester.pumpAndSettle();
      expect(find.textContaining('Operating hours end before'), findsOneWidget);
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
      parking.onLoad = ({required refresh}) async {
        if (refresh) parking.options = [testOption(freeSpaces: 5)];
      };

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
      final automatic = Completer<void>();
      parking.onLoad = ({required refresh}) async {
        if (!refresh) return await automatic.future;
        parking.options = [testOption(freeSpaces: 5)];
      };
      await tester.leaveAndReturn(settle: false);

      await tester.fling(
        find.byType(ParkingOptionCard),
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      automatic.completeError(const NoConnectionException());
      await tester.pumpAndSettle();

      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.text('No connection'), findsNothing);
      expect(find.text('5 of 100 spaces free'), findsOneWidget);
    });

    testWidgets('is up to date after coming back to the app', (tester) async {
      await openLoadedResults(tester, [testOption()]);
      parking.onLoad = ({required refresh}) async {
        parking.options = [
          testOption(
            freeSpaces: 5,
            workHours: '08:00-18:00',
            openingStatus: OpeningStatus.closesDuringStay,
          ),
        ];
      };

      await tester.leaveAndReturn();

      expect(find.text('5 of 100 spaces free'), findsOneWidget);
      expect(find.textContaining('Closes before'), findsOneWidget);
    });

    group('with saved data', () {
      Future<void> openOffline(WidgetTester tester) async {
        parking
          ..options = [testOption(id: 1, areFreeSpacesOutdated: true)]
          ..onLoad = ({required refresh}) async {
            throw const NoConnectionException();
          };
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
        final loading = Completer<void>();
        parking.onLoad = ({required refresh}) => loading.future;

        await tester.tap(find.text('Try again'));
        await tester.pump();
        final button = tester.widget<TextButton>(find.byType(TextButton));
        expect(button.onPressed, isNull);

        expect(parking.loads.last, isTrue);
        loading.complete();
        await tester.pumpAndSettle();
        expect(find.text('No connection'), findsNothing);
      });

      testWidgets('stays when pulling down fails too', (tester) async {
        await openOffline(tester);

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
      parking.onLoad = ({required refresh}) async {
        parking.options = [testOption(freeSpaces: 5)];
      };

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
        expect(map.radiusInMeters, search.radiusInMeters);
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

      parking.onLoad = ({required refresh}) async {
        parking.options = [testOption()];
      };
      await tester.tap(find.text('Change search'));
      await tester.pumpAndSettle();
      await tester.dragSlider(ofStay: false, by: 800);
      await tester.pumpAndSettle();

      expect(parking.searches.last.radiusInMeters, 3000);
      expect(find.byType(ParkingOptionCard), findsOneWidget);
    });

    testWidgets('says when only a car park farther away was found', (
      tester,
    ) async {
      await openLoadedResults(tester, [testOption(meters: 2400)]);
      const notice = 'No car park within 1 km. This is the nearest one.';
      expect(find.text(notice), findsOneWidget);
      expect(find.byType(ParkingOptionCard), findsOneWidget);

      await tester.tap(find.byTooltip('Show map'));
      await tester.pumpAndSettle();
      expect(find.text(notice), findsOneWidget);
      final map = tester.widget<AppMap>(find.byType(AppMap));
      expect(map.radiusInMeters, 2400);
    });

    testWidgets('follows changes of the search', (tester) async {
      await openLoadedResults(tester, [testOption()]);
      final loads = parking.loads.length;

      await tester.tap(find.byTooltip('Change search'));
      await tester.pumpAndSettle();
      await tester.dragSlider(ofStay: true, by: 800);
      await tester.dragSlider(ofStay: false, by: -800);
      await tester.pumpAndSettle();

      // The controls are still open above the results.
      expect(find.text('500 m'), findsOneWidget);
      expect(
        find.textContaining('Estimated total price for 24 hours'),
        findsOneWidget,
      );
      final latest = parking.searches.last;
      expect(latest.visit.stay, const Duration(hours: 24));
      expect(latest.radiusInMeters, 500);
      expect(latest.destination, search.destination);
      expect(parking.loads.length, greaterThan(loads));
      expect(parking.watching, 1);

      await tester.tapAt(const Offset(400, 20));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.text('24 hours'), findsOneWidget);
    });

    testWidgets('explains an error and can try again', (tester) async {
      parking.onLoad = ({required refresh}) async {
        throw const NoConnectionException();
      };
      await openResults(tester);
      await tester.pumpAndSettle();
      expect(find.text('No connection'), findsOneWidget);

      parking.onLoad = ({required refresh}) async {
        parking.options = [testOption()];
      };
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
