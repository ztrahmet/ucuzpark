import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/home/home_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';
import 'package:ucuzpark/presentation/sheet/sheet.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';
import 'package:ucuzpark/presentation/sheet/sheet_title.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';

/// How the only sheet of the app moves.
void main() {
  const frame = Duration(milliseconds: 16);

  Future<FakeMapCanvas> start(WidgetTester tester, [String address = '/']) {
    return tester.startApp(
      address: address,
      parking: FakeParkingRepository(options: [testOption()]),
    );
  }

  group('the start page', () {
    testWidgets('becomes the search when it is pulled up', (tester) async {
      await start(tester);
      final low = tester.sheetHeight;
      final finger = await tester.pull(find.text('Where to?'), -200);
      // It follows the finger.
      expect(tester.sheetHeight, closeTo(low + 170, 15));

      await finger.up();
      await tester.pump();
      await tester.pump(frame);
      // The same sheet goes on from there.
      expect(tester.sheetHeight, greaterThan(low + 150));
      await tester.settle();
      expect(find.byType(SearchPage), findsOneWidget);
      expect(tester.sheetHeight, greaterThan(800));
    });

    testWidgets('springs back after a small pull', (tester) async {
      await start(tester);
      final low = tester.sheetHeight;
      final finger = await tester.pull(find.text('Where to?'), -60);
      expect(tester.sheetHeight, greaterThan(low + 30));

      await finger.up();
      await tester.settle();
      expect(find.byType(HomePage), findsOneWidget);
      expect(tester.sheetHeight, low);
    });

    testWidgets('resists more and more when it is pushed down', (tester) async {
      await start(tester);
      final low = tester.sheetHeight;
      final finger = await tester.pull(find.text('Where to?'), 100);
      final pushed = low - tester.sheetHeight;
      expect(pushed, inInclusiveRange(15, 60));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, 6));
      }
      expect(low - tester.sheetHeight, lessThan(2 * pushed - 3));

      await finger.up();
      await tester.settle();
      expect(tester.sheetHeight, low);
    });
  });

  testWidgets('a quick pull moves the sheet farther than the finger', (
    tester,
  ) async {
    await start(tester, modaResults);
    final half = tester.sheetHeight;
    await (await tester.pull(find.text('Cheapest'), -100)).up();
    await tester.settle();
    expect(tester.sheetHeight, half);

    await tester.fling(find.text('Cheapest'), const Offset(0, -100), 1500);
    await tester.settle();
    expect(tester.sheetHeight, greaterThan(half + 200));
  });

  testWidgets('the sheet starts over when the phone is turned', (tester) async {
    tester.view
      ..physicalSize = const Size(844, 390) * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await start(tester, modaResults);
    // Also after a finger has moved it.
    await (await tester.pull(find.text('Cheapest'), -60)).up();
    await tester.settle();

    tester.view.physicalSize = const Size(390, 844) * 3;
    await tester.settle();
    expect(tester.sheetHeight, closeTo(0.56 * 844, 1));
  });

  testWidgets('the sheet is below the map on a tablet held upright', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 1280)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await start(tester, modaResults);

    expect(tester.getSize(find.byType(SheetContent).last).width, 800);
    expect(tester.sheetHeight, closeTo(0.56 * 1280, 1));
  });

  testWidgets('a finger can catch the moving sheet', (tester) async {
    await start(tester, modaResults);
    await tester.fling(find.text('Cheapest'), const Offset(0, -100), 1500);
    await tester.pump(frame);
    await tester.pump(frame * 3);
    final finger = await tester.startGesture(const Offset(195, 700));
    final height = tester.sheetHeight;
    await tester.pump(frame * 10);
    expect(tester.sheetHeight, height);

    await finger.up();
    await tester.settle();
    expect(tester.sheetHeight, isNot(height));
  });

  testWidgets('its round corners go around the buttons evenly', (tester) async {
    await start(tester, '/settings');
    final sheet = tester.getRect(find.byType(Sheet));
    final corner = sheet.bottomRight - Offset(0, tester.sheetHeight);
    final close = tester.getCenter(find.bySemanticsLabel('Close'));
    expect(
      (corner.dx - close.dx, close.dy - corner.dy),
      (SheetTitle.corner, SheetTitle.corner),
    );

    await tester.tapText('About');
    final back = tester.getCenter(find.bySemanticsLabel('Back').hitTestable());
    expect(back, Offset(SheetTitle.corner, close.dy));
  });

  group('the settings', () {
    testWidgets('leave the sheet and the map as they were', (tester) async {
      final map = await start(tester, modaResults);
      final half = tester.sheetHeight;
      // Right up to the top.
      await tester.drag(find.text('Cheapest'), const Offset(0, -500));
      await tester.settle();
      final (top, covered) = (tester.sheetHeight, map.covered);
      expect(top, greaterThan(half));

      await tester.tapButton('Settings');
      expect(tester.sheetHeight, greaterThan(top));
      expect(map.covered, covered);
      await tester.tapButton('Close');
      expect(tester.sheetHeight, top);
    });

    testWidgets('can be caught while they open', (tester) async {
      await start(tester, modaResults);
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pump();
      await tester.pump(frame * 6);
      final finger = await tester.startGesture(const Offset(195, 700));
      final height = tester.sheetHeight;
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, 10));
        await tester.pump(frame);
      }
      expect(tester.sheetHeight, closeTo(height - 70, 15));
      await finger.up();
      await tester.settle();
    });
  });
}
