import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/main/connection_bar.dart';
import 'package:ucuzpark/presentation/main/top_bar.dart';
import 'package:ucuzpark/presentation/results/time_chooser.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';

void main() {
  late FakeParkingRepository parking;
  late Connection connection;

  setUp(() {
    parking = FakeParkingRepository(options: [testOption()]);
    connection = Connection(const Stream.empty());
  });

  Future<void> lose() async {
    await connection
        .watch<void>(() async => throw const NoConnectionException())
        .catchError((_) {});
  }

  Future<FakeMapCanvas> open(WidgetTester tester, String address) => tester
      .startApp(address: address, parking: parking, connection: connection);

  group('the connection bar', () {
    testWidgets('says it on every page, and hides nothing', (tester) async {
      for (final address in [
        '/',
        '/search',
        '/settings',
        '/settings/language',
        '/settings/about/licences',
        modaResults,
        modaCarPark(7),
      ]) {
        connection = Connection(const Stream.empty());
        await open(tester, address);
        await lose();
        await tester.settle();
        final text = find.textContaining('Offline').hitTestable();
        expect(text, findsOneWidget, reason: address);

        final end = ConnectionBar.heightOf(tester.element(text));
        for (final other in find.byType(Tappable).hitTestable().evaluate()) {
          final box = other.renderObject! as RenderBox;
          final top = box.localToGlobal(Offset.zero).dy;
          expect(top == 0 || top >= end, isTrue, reason: '$address $other');
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('is below the camera and the status bar', (tester) async {
      const top = 50.0;
      await open(tester, '/');
      tester.view
        ..padding = const FakeViewPadding(top: top * 3)
        ..viewPadding = const FakeViewPadding(top: top * 3);
      await lose();
      await tester.settle();

      final text = tester.getRect(find.textContaining('Offline'));
      expect(text.top, greaterThanOrEqualTo(top));
      final button = find.bySemanticsLabel('Settings');
      expect(tester.getRect(button).top, greaterThan(text.bottom));
    });

    testWidgets('moves the page down, and back when it is there again', (
      tester,
    ) async {
      await open(tester, '/settings');
      final title = find.text('Settings').hitTestable();
      final before = tester.getTopLeft(title).dy;
      await lose();
      await tester.settle();
      expect(tester.getTopLeft(title).dy, greaterThan(before + 30));

      await connection.watch(() async {});
      await tester.settle();
      expect(find.textContaining('Offline'), findsNothing);
      expect(tester.getTopLeft(title).dy, before);
    });

    testWidgets('leaves the map and the pulled sheet where they are', (
      tester,
    ) async {
      final map = await open(tester, modaResults);
      final (area, covered) = (map.area, map.covered);
      final fade = find.descendant(
        of: find.byType(TopBar),
        matching: find.byWidgetPredicate(
          (widget) => widget is Container && widget.decoration != null,
        ),
      );
      final faded = tester.getRect(fade.first).bottom;
      await tester.drag(
        find.byType(ChoiceBar<ResultOrder>),
        const Offset(0, -260),
      );
      await tester.settle();
      final height = tester.getTopLeft(find.byType(TimeChooser)).dy;

      await lose();
      await tester.settle();
      expect((map.area, map.covered), (area, covered));
      expect(tester.getRect(fade.first).bottom, faded);
      expect(
        tester.getTopLeft(find.byType(TimeChooser)).dy,
        inInclusiveRange(height, height + 60),
      );
    });

    testWidgets('says it also before anything was loaded', (tester) async {
      parking.options = null;
      await open(tester, '/');
      await lose();
      await tester.settle();
      expect(find.text('No connection').hitTestable(), findsOneWidget);
    });

    testWidgets('says that the service is down before anything was loaded', (
      tester,
    ) async {
      parking
        ..options = null
        ..onLoadCity = () async => throw const ServerErrorException(503);
      await open(tester, '/');
      expect(find.text('Service down'), findsOneWidget);

      parking.onLoadCity = () async => parking.options = [testOption()];
      await tester.tapText('Try again');
      expect(find.text('Service down'), findsNothing);
    });

    testWidgets('leaves an error to the page that has nothing else to show', (
      tester,
    ) async {
      parking
        ..options = null
        ..onLoad = ({required refresh}) async {
          throw const ServerErrorException(503);
        };
      for (final address in [modaResults, modaCarPark(7)]) {
        await open(tester, address);
        expect(find.text('The service is not available'), findsOneWidget);
        expect(find.text('Service down'), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('does not care about old prices on the start page', (
      tester,
    ) async {
      // That page does not show any.
      final old = testTime.subtract(const Duration(days: 3));
      parking.options = [testOption(dataFrom: old), testOption(id: 8)];
      await open(tester, '/');
      await lose();
      await tester.settle();
      expect(find.text('Offline · just now'), findsOneWidget);
    });

    testWidgets('says it at once, and loads as soon as it is back', (
      tester,
    ) async {
      final networks = StreamController<List<ConnectivityResult>>();
      connection = Connection(networks.stream);
      await open(tester, modaResults);
      networks.add([.none]);
      await tester.settle();
      expect(find.textContaining('Offline').hitTestable(), findsOneWidget);
      expect(parking.loads, hasLength(1));

      networks.add([.wifi]);
      await tester.settle();
      expect(find.textContaining('Offline'), findsNothing);
      expect(parking.loads, hasLength(2));
    });

    testWidgets('looks for it every minute, also if all data is new', (
      tester,
    ) async {
      await open(tester, '/');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(minutes: 1));
      expect(parking.cityLoads, [false, false]);

      await lose();
      await tester.pump(const Duration(minutes: 1));
      expect(parking.cityLoads, [false, false, true]);
      await tester.settle();
      await tester.tapText('Try again');
      expect(parking.cityLoads, [false, false, true, true]);
    });
  });
}
