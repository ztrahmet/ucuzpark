import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/home/home_page.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/mocks.dart';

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
  });

  Future<FakeMapCanvas> start(WidgetTester tester, {String address = '/'}) {
    return tester.startApp(
      address: address,
      parking: parking,
      places: places,
      location: location,
    );
  }

  const phone = GeoPoint(41.03, 28.98);
  final here = CurrentLocation(phone, foundAt: testTime);

  /// Where the map shows two points, which tells its place and its size.
  List<Offset> view(FakeMapCanvas map) => [
    map.positionOf(center),
    map.positionOf(center.moved(north: 1000, east: 1000)),
  ];

  void expectView(FakeMapCanvas map, List<Offset> expected) {
    for (final (index, position) in view(map).indexed) {
      expect(position.dx, closeTo(expected[index].dx, 1));
      expect(position.dy, closeTo(expected[index].dy, 1));
    }
  }

  group('the map', () {
    testWidgets('is as the user left it after a car park', (tester) async {
      location.allowed = here;
      final place = phone.moved(north: 300, east: 900);
      parking.options = [testOption(meters: null, location: place)];
      final map = await start(tester);

      for (final way in const [Offset(-150, 90), Offset(60, 40)]) {
        await tester.dragFrom(const Offset(200, 400), way);
        await tester.settle();
        final before = view(map);

        await tester.tapAt(map.positionOf(place));
        await tester.settle();
        expect(find.byType(CarParkPage), findsOneWidget);
        // Closer to it.
        expect(map.positionOf(place).dx, closeTo(195, 1));
        expect(
          (view(map).last - view(map).first).distance,
          greaterThan((before.last - before.first).distance * 2),
        );

        await tester.pressBack();
        expectView(map, before);
      }
    });

    testWidgets('is as the user left it between the results, too', (
      tester,
    ) async {
      final map = await start(tester, address: modaResults);
      await tester.dragFrom(const Offset(60, 200), const Offset(70, 80));
      await tester.settle();
      final before = view(map);

      await tester.tapText('Test Otoparkı 7');
      expect(find.byType(CarParkPage), findsOneWidget);
      await tester.pressBack();
      expectView(map, before);
    });

    testWidgets('stays at the destination on the start page', (tester) async {
      location.allowed = here;
      final map = await start(tester, address: modaCarPark(7));
      await tester.pressBack();
      await tester.pressBack();

      expect(find.byType(HomePage), findsOneWidget);
      expect(map.positionOf(center).dx, closeTo(195, 1));
    });

    testWidgets('only follows the phone until it is touched', (tester) async {
      final map = await start(tester);
      location.allowed = here;
      await tester.leaveAndReturn();
      expect(map.positionOf(phone).dx, closeTo(195, 1));

      await tester.dragFrom(const Offset(200, 400), const Offset(-150, 90));
      await tester.settle();
      final before = view(map);
      location.allowed = CurrentLocation(center, foundAt: testTime);
      await tester.leaveAndReturn();
      expectView(map, before);
    });

    testWidgets('never shows the price for another visit', (tester) async {
      // The start page is about one hour, and the page of a car park about the
      // usual stay.
      final city = testOption(meters: null, kurus: 11000, location: phone);
      final own = testOption(meters: null, location: phone);
      parking = FakeParkingRepository(options: [own], city: [city]);
      location.allowed = here;
      final map = await start(tester);
      await tester.tapAt(map.positionOf(phone));
      await tester.pump();
      expect(find.text('₺110', skipOffstage: false), findsNothing);
      // What the known tariff says about 2 hours, on the map and on the page.
      expect(find.text('₺370', skipOffstage: false), findsNWidgets(2));

      await tester.settle();
      expect(find.text('₺170'), findsNWidgets(2));
      expect(find.text('₺110'), findsNothing);
    });

    testWidgets('shows a destination that was chosen at a car park', (
      tester,
    ) async {
      const other = Place(name: 'Other', area: 'Fatih', location: phone);
      places.recent = [other];
      final map = await start(tester, address: modaCarPark(7));
      await tester.pressBack();
      await tester.tapText('Test Otoparkı 7');
      await tester.tapText('Moda');
      await tester.tapText('Other');

      expect(find.byType(ResultsPage), findsOneWidget);
      expect(map.positionOf(phone).dx, closeTo(195, 1));
    });

    testWidgets('keeps its place when the sheet moves', (tester) async {
      final map = await start(tester, address: modaResults);
      await tester.dragFrom(const Offset(60, 200), const Offset(100, 0));
      await tester.settle();
      final covered = map.covered;
      final moved = map.positionOf(center).dx;
      expect(moved, greaterThan(250));

      await tester.drag(find.text('Cheapest'), const Offset(0, 400));
      await tester.settle();
      expect(map.covered, isNot(covered));
      expect(map.positionOf(center).dx, closeTo(moved, 1));
    });

    testWidgets('keeps its place when the phone is turned', (tester) async {
      final map = await start(tester);
      await tester.dragFrom(const Offset(200, 400), const Offset(-150, 90));
      await tester.settle();
      final middle = map.positions.toPoint(
        map.covered.deflateRect(Offset.zero & const Size(390, 844)).center,
      );

      tester.view.physicalSize = const Size(844, 390) * 3;
      await tester.settle();
      final visible = map.covered.deflateRect(
        Offset.zero & const Size(844, 390),
      );
      expect((map.positionOf(middle) - visible.center).distance, lessThan(1));
    });

    testWidgets('can be touched before it has started', (tester) async {
      places.recent = [moda];
      final map = FakeMapCanvas()..isReady = false;
      await tester.startApp(parking: parking, places: places, map: map);
      await tester.tapAt(const Offset(200, 300));
      await tester.tapText('Moda');

      expect(map.area, MapArea.around(center, radiusInMeters: 1000));
    });

    testWidgets('can be pinched with a finger on its credit', (tester) async {
      final map = await start(tester);
      final before = view(map);
      final credit = tester.getCenter(
        find.text('© OpenMapTiles © OpenStreetMap'),
      );
      final one = await tester.startGesture(credit, pointer: 11);
      final other = await tester.startGesture(
        credit - const Offset(0, 100),
        pointer: 12,
      );
      for (var i = 0; i < 10; i++) {
        await other.moveBy(const Offset(0, -20));
        await tester.pump();
      }
      await one.up();
      await other.up();
      await tester.settle();

      expect(
        (view(map).last - view(map).first).distance,
        greaterThan((before.last - before.first).distance * 1.5),
      );
    });
  });
}
