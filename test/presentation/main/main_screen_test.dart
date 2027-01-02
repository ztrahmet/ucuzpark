import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/home/home_page.dart';
import 'package:ucuzpark/presentation/main/top_bar.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';
import 'package:ucuzpark/presentation/settings/settings_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/mocks.dart';

/// From the start to a car park, and back.
void main() {
  const center = GeoPoint(41, 29);
  const moda = Place(name: 'Moda', area: 'Kadıköy', location: center);

  late FakeParkingRepository parking;
  late MockPlaceRepository places;
  late MockLocationService location;

  setUp(() {
    parking = FakeParkingRepository(options: [testOption()]);
    places = MockPlaceRepository();
    location = MockLocationService();
    when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
  });

  Future<FakeMapCanvas> start(WidgetTester tester, {String address = '/'}) {
    return tester.startApp(
      address: address,
      parking: parking,
      places: places,
      location: location,
    );
  }

  group('the start page', () {
    testWidgets('is in English, or in Turkish if the phone is', (tester) async {
      await tester.startApp();
      expect(find.text('Where to?'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.startApp(language: 'tr');
      expect(find.text('Nereye?'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.startApp(language: 'de');
      expect(find.text('Where to?'), findsOneWidget);
    });

    testWidgets('has no old error after the results were loaded', (
      tester,
    ) async {
      parking.onLoadCity = () async => throw const NoConnectionException();
      places.recent = [moda];
      await start(tester);
      expect(find.textContaining('Offline'), findsOneWidget);

      parking.onLoadCity = () async {};
      await tester.tapText('Moda');
      await tester.pressBack();
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.textContaining('Offline'), findsNothing);
    });

    testWidgets('leads to the results for a place, and back', (tester) async {
      await start(tester);
      await tester.tapText('Where to?');
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.search('Moda');
      await tester.tapText('Kadıköy');

      expect(find.byType(ResultsPage), findsOneWidget);
      expect(find.text('Moda'), findsOneWidget);
      expect(parking.searches, {
        const ParkingSearch(
          destination: moda,
          visit: Visit(stay: Duration(hours: 2)),
          radiusInMeters: 1000,
        ),
      });

      await tester.tapButton('Back');
      expect(find.byType(HomePage), findsOneWidget);
      // It is offered again.
      await tester.tapText('Moda');
      expect(find.byType(ResultsPage), findsOneWidget);
    });

    testWidgets('shows the results for a tapped point', (tester) async {
      final map = await start(tester);
      // Far away from the car park.
      await tester.tapAt(const Offset(60, 400));
      await tester.settle();

      expect(find.text('Point on the map'), findsOneWidget);
      final MapPoint(location: point) =
          parking.searches.single.destination as MapPoint;
      // The map moved there.
      expect(map.positionOf(point).dx, closeTo(195, 1));
    });

    testWidgets('ignores a point outside Istanbul', (tester) async {
      location.allowed = CurrentLocation(
        const GeoPoint(41.59, 29.94),
        foundAt: testTime,
      );
      final map = await start(tester);
      await tester.tapAt(map.positionOf(const GeoPoint(41.601, 29.94)));
      await tester.settle();

      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('opens a tapped car park without a destination', (
      tester,
    ) async {
      location.allowed = CurrentLocation(center, foundAt: testTime);
      parking.options = [
        testOption(meters: null, location: center.moved(north: 400, east: 200)),
      ];
      final map = await start(tester);
      final dot = map.positionOf(center.moved(north: 400, east: 200));
      await tester.tapAt(dot + const Offset(15, 10));
      await tester.settle();

      expect(find.byType(CarParkPage), findsOneWidget);
      expect(find.text('100 spaces'), findsOneWidget);
      await tester.pressBack();
      expect(find.byType(HomePage), findsOneWidget);
    });
  });

  group('going back', () {
    testWidgets('closes one page at a time', (tester) async {
      await start(
        tester,
        address: modaCarPark(7).replaceFirst('?', '/settings/about/licences?'),
      );
      for (final title in ['About', 'Settings']) {
        await tester.pressBack();
        expect(find.text(title), findsWidgets);
      }
      await tester.pressBack();
      expect(find.byType(CarParkPage), findsOneWidget);
      await tester.pressBack();
      expect(find.byType(ResultsPage), findsOneWidget);
      await tester.pressBack();
      expect(find.byType(HomePage), findsOneWidget);
      // Only the start page is still working.
      expect(parking.watching, 1);
    });

    testWidgets('can close while new results arrive', (tester) async {
      await start(tester, address: modaResults);
      parking.options = [testOption(kurus: 20000)];
      await tester.runAsync(pumpEventQueue);
      await tester.pressBack();

      expect(tester.takeException(), isNull);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('leaves the app on the start page only', (tester) async {
      var exits = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') exits++;
          return null;
        },
      );
      await start(tester, address: modaResults);
      await tester.pressBack();
      expect(exits, 0);
      await tester.pressBack();
      expect(exits, 1);
    });
  });

  testWidgets('a page is opened only once when it is tapped twice', (
    tester,
  ) async {
    await start(tester, address: modaResults);
    await tester.tap(find.text('Test Otoparkı 7'));
    await tester.tap(find.text('Test Otoparkı 7'));
    await tester.settle();
    expect(find.byType(CarParkPage), findsOneWidget);

    await tester.pressBack();
    expect(find.byType(CarParkPage), findsNothing);
  });

  group('beside the map in landscape', () {
    testWidgets('the settings are opened only once', (tester) async {
      tester.useLandscape();
      await start(tester);
      await tester.tapButton('Settings');
      await tester.tapButton('Settings');
      expect(find.byType(SettingsPage), findsOneWidget);

      await tester.pressBack();
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('the buttons have room as soon as the phone is turned', (
      tester,
    ) async {
      tester.useLandscape();
      await start(tester, address: modaResults);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TopBar)).width, 390);
    });

    testWidgets('a car park takes the place of the settings', (tester) async {
      tester.useLandscape();
      parking.options = [testOption(location: Istanbul.center)];
      final map = await start(tester);
      await tester.tapButton('Settings');
      await tester.tapAt(map.positionOf(Istanbul.center));
      await tester.settle();
      expect(find.byType(CarParkPage), findsOneWidget);

      await tester.pressBack();
      expect(find.byType(HomePage), findsOneWidget);
    });
  });

  group('the lower edge, where a swipe leaves the app,', () {
    void useGestures(WidgetTester tester) {
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 32 * 3);
    }

    testWidgets('moves nothing and does not open the search', (tester) async {
      await start(tester);
      useGestures(tester);
      await tester.pump();
      final pill = find.text('Where to?');
      final before = tester.getRect(pill);

      final finger = await tester.startGesture(const Offset(195, 840));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(
          const Offset(0, -50),
          timeStamp: Duration(milliseconds: 10 * i),
        );
      }
      await tester.pump();
      expect(tester.getRect(pill), before);

      // Android takes the finger away in the middle of the movement.
      await finger.cancel();
      await tester.settle();
      expect(find.byType(SearchPage), findsNothing);
    });

    testWidgets('lets a tap through to a button', (tester) async {
      parking.options = [for (var id = 1; id < 9; id++) testOption(id: id)];
      await start(tester, address: modaResults);
      useGestures(tester);
      await tester.pump();
      await tester.tapAt(const Offset(195, 840));
      await tester.settle();
      expect(find.byType(CarParkPage), findsOneWidget);
    });
  });
}
