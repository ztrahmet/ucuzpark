import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/app/app.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/car_park/price_card.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';

/// How one finger scrolls the content and moves the sheet.
void main() {
  const frame = Duration(milliseconds: 16);

  final options = [
    testOption(),
    for (var id = 8; id < 20; id++)
      testOption(
        id: id,
        location: const GeoPoint(41, 29).moved(north: 50.0 * id),
      ),
  ];

  Future<FakeMapCanvas> start(WidgetTester tester, [String address = '/']) {
    return tester.startApp(
      address: address,
      parking: FakeParkingRepository(options: options),
    );
  }

  testWidgets('a list springs back at its end', (tester) async {
    await start(tester, modaResults);
    await tester.scrollTo(find.text('Test Otoparkı 19'));
    final last = find.text('Test Otoparkı 19');
    await tester.drag(last, const Offset(0, -400));
    await tester.settle();
    final end = tester.getTopLeft(last).dy;

    final finger = await tester.pull(last, -100);
    expect(tester.getTopLeft(last).dy, lessThan(end - 10));
    for (var i = 0; i < 3; i++) {
      await finger.moveBy(const Offset(0, -100));
    }
    await tester.pump();
    // However far the finger goes.
    expect(tester.getTopLeft(last).dy, greaterThan(end - 90));
    await finger.up();
    await tester.settle();
    expect(tester.getTopLeft(last).dy, closeTo(end, 0.5));
  });

  testWidgets('a thrown list hardly goes over its end', (tester) async {
    await start(tester, modaResults);
    await tester.scrollTo(find.text('Test Otoparkı 19'));
    final last = find.text('Test Otoparkı 19');
    await tester.drag(last, const Offset(0, -400));
    await tester.settle();
    final end = tester.getTopLeft(last).dy;

    await tester.drag(last, const Offset(0, 60));
    await tester.fling(last, const Offset(0, -60), 5000);
    var farthest = end;
    for (var i = 0; i < 30; i++) {
      await tester.pump(frame);
      farthest = min(farthest, tester.getTopLeft(last).dy);
    }
    expect(end - farthest, inExclusiveRange(1, 70));
    await tester.settle();
  });

  testWidgets('one pull first scrolls to the start and then moves the sheet', (
    tester,
  ) async {
    await start(tester, modaResults);
    final half = tester.sheetHeight;
    final row = find.text('Test Otoparkı 9');
    await tester.drag(find.text('Cheapest'), const Offset(0, -400));
    await tester.settle();
    final top = tester.sheetHeight;
    expect(top, greaterThan(half));
    final before = tester.getTopLeft(row).dy;
    await (await tester.pull(row, -120)).up();
    await tester.settle();
    final scrolled = before - tester.getTopLeft(row).dy;
    expect(scrolled, greaterThan(60));
    expect(tester.sheetHeight, top);

    // Some of it was scrolled before, too.
    final finger = await tester.pull(row, 250);
    expect(top - tester.sheetHeight, lessThan(250 - 20 - scrolled));
    expect(top - tester.sheetHeight, greaterThan(20));
    await finger.up();
    await tester.settle();
  });

  group('content only scrolls while the sheet is at its full height', () {
    /// How far the visible page is scrolled.
    double scrolled(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(SheetContent).last,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Scrollable &&
                      widget.axisDirection == AxisDirection.down,
                ),
              )
              .first,
        )
        .position
        .pixels;

    /// So quick that the finger is gone before anything has followed it. That
    /// happens where a tap would do something else.
    Future<void> flick(WidgetTester tester, String text, double pixels) async {
      final finger = await tester.startGesture(
        tester.getCenter(find.text(text).hitTestable()),
      );
      await finger.moveBy(
        Offset(0, pixels / 6),
        timeStamp: const Duration(milliseconds: 8),
      );
      await finger.moveBy(
        Offset(0, pixels),
        timeStamp: const Duration(milliseconds: 16),
      );
      await finger.up(timeStamp: const Duration(milliseconds: 17));
      await tester.settle();
    }

    testWidgets('after quick flicks', (tester) async {
      tester.useShortPhone();
      await start(tester, modaCarPark(7));
      final low = tester.sheetHeight;
      await flick(tester, '4 h', -60);
      final top = tester.sheetHeight;
      expect(top, greaterThan(low));
      expect(scrolled(tester), 0);

      // Now it is the turn of the content.
      await flick(tester, '4 h', -60);
      expect(tester.sheetHeight, top);
      expect(scrolled(tester), greaterThan(0));

      await flick(tester, 'Full tariff and address', 60);
      expect(tester.sheetHeight, top);
      expect(scrolled(tester), 0);
      await flick(tester, '4 h', 60);
      expect(tester.sheetHeight, low);
    });

    testWidgets('after the phone was turned', (tester) async {
      await start(tester, modaResults);
      await tester.scrollTo(find.text('Test Otoparkı 19'));
      final top = tester.sheetHeight;
      tester.view.physicalSize = const Size(844, 390) * 3;
      await tester.settle();
      expect(scrolled(tester), greaterThan(0));

      tester.view.physicalSize = const Size(390, 844) * 3;
      await tester.settle();
      expect(scrolled(tester), greaterThan(0));
      expect(tester.sheetHeight, top);
    });

    testWidgets('when a screen reader goes to the end', (tester) async {
      tester.useShortPhone();
      await start(tester, modaCarPark(7));
      final low = tester.sheetHeight;
      final last = find.text('Open 24 hours', skipOffstage: false);
      tester.renderObject(last).showOnScreen();
      await tester.settle();

      expect(tester.sheetHeight, greaterThan(low));
      expect(last.hitTestable(), findsOneWidget);
    });

    for (final (name, address) in [
      ('results', modaResults),
      ('a car park', modaCarPark(7)),
    ]) {
      testWidgets('whatever the fingers do on $name', (tester) async {
        tester.useShortPhone();
        await start(tester, address);
        final heights = <double>{};
        final random = Random(7);

        for (var i = 0; i < 60; i++) {
          final finger = await tester.startGesture(
            Offset(195, 340 + random.nextDouble() * 200),
          );
          var time = Duration.zero;
          final moves = 1 + random.nextInt(7);
          // Enough to be no tap.
          var way =
              (20 + random.nextInt(50)) * (random.nextBool() ? 1.0 : -1.0);
          for (var j = 0; j < moves; j++) {
            if (random.nextInt(5) == 0) way = -way;
            time += const Duration(milliseconds: 8);
            await finger.moveBy(Offset(0, way), timeStamp: time);
            if (random.nextBool()) await tester.pump(frame);
          }
          await finger.up(timeStamp: time);
          // Sometimes the next finger catches it while it still moves.
          if (random.nextInt(3) == 0) {
            await tester.pump(frame * random.nextInt(12));
            continue;
          }
          await tester.pumpAndSettle();
          if (find.byType(CarParkPage).evaluate().isEmpty &&
              name == 'a car park') {
            fail('The page was closed.');
          }
          heights.add(tester.sheetHeight);
          if (scrolled(tester) > 0) {
            expect(tester.sheetHeight, heights.reduce(max), reason: 'touch $i');
          }
        }
        // Only where it can rest, which are more places in the results.
        final places = name == 'results' ? 3 : 2;
        expect(heights, hasLength(inInclusiveRange(2, places)));
        await tester.settle();
      });
    }
  });

  testWidgets('nothing can be seen through the header', (tester) async {
    tester.useShortPhone();
    await start(tester, modaCarPark(7));
    final card = find.byType(PriceCard);
    await tester.drag(card, const Offset(0, -260));
    await tester.settle();
    await tester.drag(card, const Offset(0, -90));
    await tester.settle();
    final title = tester.getRect(find.text('Test Otoparkı 7').hitTestable());
    // Behind the title and next to it.
    expect(
      tester.getRect(card).contains(title.bottomRight + const Offset(100, 0)),
      isTrue,
    );
    final picture = await tester.runAsync(
      () => captureImage(tester.element(find.byType(UcuzParkApp))),
    );
    final pixels = await tester.runAsync(picture!.toByteData);
    final scale = picture.width / 390;
    for (var y = title.top; y < title.bottom + 8; y++) {
      for (final x in const [250, 300]) {
        final at = (y * scale).round() * picture.width + (x * scale).round();
        // No blue in the yellow card, and less than all of it in grey boxes.
        expect(pixels!.getUint8(4 * at + 2), 255, reason: 'at $x, $y');
      }
    }
  });
}
