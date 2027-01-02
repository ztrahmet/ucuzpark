import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/about/about_page.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/parking/price_text.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/settings/settings_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';

/// How the pages in the sheet change.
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

  /// How much of a page can be seen while it fades.
  double opacityOf(WidgetTester tester, Type page) => tester
      .widgetList<FadeTransition>(
        find.ancestor(
          of: find.byType(page),
          matching: find.byType(FadeTransition),
        ),
      )
      .fold(1, (opacity, fade) => opacity * fade.opacity.value);

  testWidgets('the settings slide to their pages, and fade for others', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();
    await tester.pump(frame * 12);
    final title = find.descendant(
      of: find.byType(SettingsPage),
      matching: find.text('Settings'),
    );
    expect(tester.getTopLeft(title).dx, 16);
    await tester.settle();

    await tester.tap(find.text('About'));
    await tester.pump();
    await tester.pump(frame * 12);
    expect(tester.getTopLeft(title).dx, lessThan(0));
    expect(tester.getTopLeft(find.byType(AboutPage)).dx, greaterThan(0));
    await tester.settle();
    expect(tester.getTopLeft(find.byType(AboutPage)).dx, 0);
  });

  testWidgets('pulling the settings down leads to the map from any page', (
    tester,
  ) async {
    await start(tester, modaResults.replaceFirst('?', '/settings/about?'));
    await tester.fling(find.text('Privacy'), const Offset(0, 300), 1500);
    await tester.pump();
    await tester.pump(frame * 5);
    // The page below appears slowly, although two pages close.
    expect(opacityOf(tester, ResultsPage), lessThan(0.3));
    expect(opacityOf(tester, SettingsPage), lessThan(0.1));
    await tester.settle();

    expect(opacityOf(tester, ResultsPage), 1);
    expect(find.byType(SettingsPage), findsNothing);
    expect(tester.sheetHeight, closeTo(0.56 * 844, 1));
  });

  testWidgets('a car park in the list flies to its page, and back', (
    tester,
  ) async {
    await start(tester, modaResults);
    final name = find.text('Test Otoparkı 7');
    final inList = tester.getTopLeft(name);

    Future<double> halfway() async {
      await tester.pump();
      await tester.pump(frame * 8);
      // The flying copies are the topmost.
      return tester.getTopLeft(name.last).dy;
    }

    await tester.tap(name);
    final there = await halfway();
    await tester.settle();
    expect(find.byType(CarParkPage), findsOneWidget);
    final onPage = tester.getTopLeft(name.hitTestable());
    expect(onPage.dy, lessThan(inList.dy));
    expect(there, inExclusiveRange(onPage.dy, inList.dy));

    await tester.binding.handlePopRoute();
    final back = await halfway();
    expect(back, inExclusiveRange(onPage.dy, inList.dy));
    await tester.settle();
    expect(tester.getTopLeft(name.hitTestable()), inList);
  });

  testWidgets('the price stays visible while its card changes', (tester) async {
    await tester.startApp(
      address: modaResults,
      // The text on the yellow card has another color than the rest.
      brightness: Brightness.dark,
      parking: FakeParkingRepository(options: options),
    );
    // Not the ones on the map, or of the other car parks.
    final price = find.byWidgetPredicate(
      (widget) => widget is PriceText && widget.option.carPark.id == 7,
      skipOffstage: false,
    );
    await tester.tap(find.text('Test Otoparkı 7'));
    await tester.pump();
    for (var i = 0; i < 13; i++) {
      await tester.pump(frame);
      expect(_mostVisible(price), greaterThan(0.9), reason: '$i');
      for (final element in price.evaluate()) {
        expect(
          DefaultTextStyle.of(element).style.color,
          AppColors.dark.onAccent,
        );
      }
    }
    await tester.settle();
  });

  testWidgets('a car park page starts with what the list shows', (
    tester,
  ) async {
    await start(tester, modaResults);
    await tester.tap(find.text('Test Otoparkı 7'));
    await tester.pump();

    final page = find.byType(CarParkPage, skipOffstage: false);
    final name = find.text('Test Otoparkı 7', skipOffstage: false);
    expect(find.descendant(of: page, matching: name), findsOneWidget);
    await tester.settle();
  });
}

/// The opacity of the one that can be seen best.
double _mostVisible(Finder finder) {
  return finder
      .evaluate()
      .map((element) {
        var opacity = 1.0;
        element.visitAncestorElements((ancestor) {
          opacity *= switch (ancestor.widget) {
            FadeTransition(opacity: final fade) => fade.value,
            Opacity(opacity: final value) => value,
            Offstage(offstage: true) => 0,
            _ => 1,
          };
          return true;
        });
        return opacity;
      })
      .reduce(max);
}
