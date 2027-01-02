import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/map/destination_pin.dart';
import 'package:ucuzpark/presentation/map/parking_map.dart';
import 'package:ucuzpark/presentation/map/price_label.dart';
import 'package:ucuzpark/presentation/results/time_chooser.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';

/// The circle, the prices and the destination on the map.
void main() {
  late FakeParkingRepository parking;

  setUp(() => parking = FakeParkingRepository(options: [testOption()]));

  Future<FakeMapCanvas> start(
    WidgetTester tester, {
    List<ParkingOption>? options,
  }) {
    if (options != null) parking.options = options;
    return tester.startApp(address: modaResults, parking: parking);
  }

  const center = GeoPoint(41, 29);

  group('the map of the results', () {
    testWidgets('shows the circle, and prices that open their car park', (
      tester,
    ) async {
      final place = center.moved(north: 500);
      final map = await start(
        tester,
        options: [testOption(location: place, meters: 500)],
      );
      // The circle is between the top buttons and the sheet.
      final top = map.positionOf(center.moved(north: 1000));
      expect(top.dy, greaterThan(64));
      final bottom = map.positionOf(center.moved(north: -1000));
      expect(
        bottom.dy,
        lessThan(tester.getTopLeft(find.byType(TimeChooser)).dy),
      );

      await tester.tapAt(map.positionOf(place));
      await tester.settle();
      expect(find.byType(CarParkPage), findsOneWidget);
    });

    testWidgets('only makes room for the visible sheet', (tester) async {
      final place = center.moved(north: 600);
      final map = await start(tester, options: [testOption(location: place)]);
      final half = map.covered.bottom;
      // Down to its header.
      await tester.drag(find.text('Cheapest'), const Offset(0, 300));
      await tester.settle();
      final header = map.covered.bottom;
      expect(header, lessThan(half));

      await tester.tapAt(map.positionOf(place));
      await tester.settle();
      expect(find.byType(CarParkPage), findsOneWidget);
      final carPark = map.covered.bottom;
      expect(carPark, greaterThan(half));

      // Changing the time updates both sheets.
      await tester.tap(find.bySemanticsLabel('Up to 1 h: ₺110'));
      await tester.settle();
      expect(map.covered.bottom, carPark);
      await tester.pressBack();
      await tester.pump(const Duration(milliseconds: 200));
      expect(map.covered.bottom, header);
    });

    testWidgets('keeps the price of the better one where there is no room', (
      tester,
    ) async {
      // Away from the credit of the map.
      final place = center.moved(north: -300, east: -500);
      final map = await start(
        tester,
        options: [
          testOption(id: 1, location: center.moved(north: 700)),
          testOption(id: 2, kurus: 20000, location: place),
          testOption(id: 3, kurus: 30000, location: place.moved(east: 60)),
        ],
      );

      expect(find.text('₺200'), findsNWidgets(2));
      // Only in the list.
      expect(find.text('₺300'), findsOneWidget);
      // The other one is a dot, which can be tapped next to the price.
      await tester.tapAt(
        map.positionOf(place.moved(east: 60)) + const Offset(0, 22),
      );
      await tester.settle();
      expect(find.byType(CarParkPage), findsOneWidget);
      expect(find.text('Test Otoparkı 3'), findsOneWidget);
    });

    testWidgets('has a line to the one farther away, or to the open one', (
      tester,
    ) async {
      int? target() => tester
          .widget<ParkingMap>(find.byType(ParkingMap))
          .content
          .target
          ?.carPark
          .id;
      await start(tester, options: [testOption()]);
      expect(target(), isNull);

      parking.options = [testOption(), testOption(id: 8, meters: 1400)];
      await tester.settle();
      expect(target(), 8);
      await tester.tapText('Test Otoparkı 7');
      expect(target(), 7);
    });

    testWidgets('keeps the pin visible when the best one is right there', (
      tester,
    ) async {
      await start(tester, options: [testOption()]);
      final price = tester.getRect(
        find.descendant(
          of: find.byType(PriceLabel),
          matching: find.text('₺170'),
        ),
      );

      final pin = tester.getRect(find.byType(DestinationPin));
      expect(price.bottom, lessThan(pin.top + 5));
    });

    testWidgets('can look farther away with the handle of the circle', (
      tester,
    ) async {
      await start(tester);
      final handle = find.text('1\u00a0km');
      await tester.drag(handle, const Offset(60, 0));
      await tester.settle();
      expect(parking.lastSearch.radiusInMeters, 2000);

      await tester.drag(find.text('2\u00a0km'), const Offset(-400, 0));
      await tester.settle();
      expect(parking.lastSearch.radiusInMeters, 500);
    });

    testWidgets('has a handle for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester);
      final handle = find.semantics.byLabel('How far away it can be');
      expect(
        tester.getSemantics(find.bySemanticsLabel('How far away it can be')),
        isSemantics(value: '1\u00a0km', increasedValue: '1.5\u00a0km'),
      );
      for (final meters in [1500, 2000, 3000]) {
        tester.semantics.increase(handle);
        await tester.settle();
        expect(parking.lastSearch.radiusInMeters, meters);
      }
      semantics.dispose();
    });

    testWidgets('can move the destination', (tester) async {
      final semantics = tester.ensureSemantics();
      final map = await start(tester);
      final pin = tester.getCenter(find.bySemanticsLabel('Your destination'));
      expect(pin.dx, closeTo(map.positionOf(center).dx, 1));
      final target = map.positions.toPoint(
        map.positionOf(center) + const Offset(40, 30),
      );
      await tester.dragFrom(pin, const Offset(40, 30));
      await tester.settle();

      final moved = parking.lastSearch.destination.location;
      expect(moved.metersTo(target), lessThan(60));
      expect(find.text('Point on the map'), findsOneWidget);
      semantics.dispose();
    });
  });
}
