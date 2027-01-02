import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/presentation/design/ruler.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';

void main() {
  late FakeParkingRepository parking;

  setUp(() => parking = FakeParkingRepository(options: [testOption()]));

  Future<void> start(
    WidgetTester tester, {
    String address = modaResults,
    Settings settings = const Settings(),
    Now? now,
  }) {
    return tester.startApp(
      address: address,
      parking: parking,
      settings: settings,
      now: now,
    );
  }

  group('the time', () {
    testWidgets('can be longer or shorter', (tester) async {
      await start(tester);
      await tester.slideRuler(5);
      expect(
        parking.lastSearch.visit.stay,
        const Duration(hours: 4, minutes: 15),
      );
      expect(find.text('4 h 15 min'), findsOneWidget);

      await tester.slideRuler(-20);
      expect(parking.lastSearch.visit.stay, const Duration(minutes: 15));
    });

    testWidgets('follows the finger at once, and the results a bit later', (
      tester,
    ) async {
      await start(tester);
      final ruler = find.byWidgetPredicate((widget) => widget is Ruler);
      // The last text is the chosen one.
      String? shown() => tester
          .widget<Text>(
            find.descendant(of: ruler, matching: find.byType(Text)).last,
          )
          .data;
      final finger = await tester.startGesture(tester.getCenter(ruler));
      await finger.moveBy(const Offset(-30, 0));
      final seen = <String?>{};
      final searches = <ParkingSearch>{};
      for (var i = 0; i < 20; i++) {
        await finger.moveBy(const Offset(-16, 0));
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(shown());
        searches.add(
          tester.widget<ResultsPage>(find.byType(ResultsPage)).search,
        );
      }
      expect(seen, hasLength(20));
      expect(searches.length, inInclusiveRange(3, 6));

      await finger.up();
      await tester.settle();
      expect(
        parking.lastSearch.visit.stay,
        greaterThan(const Duration(hours: 7)),
      );
    });

    testWidgets('can start later, and now again', (tester) async {
      await start(tester);
      await tester.tapText('Arrive');
      await tester.slideRuler(4);

      expect(
        parking.lastSearch.visit.arrival,
        testTime.add(const Duration(hours: 1)),
      );

      await tester.slideRuler(-6);
      expect(parking.lastSearch.visit.arrival, isNull);
      expect(parking.lastSearch.visit.stay, const Duration(hours: 3));
    });

    testWidgets('goes to a tapped full hour', (tester) async {
      Finder onRuler(Finder text) => find
          .descendant(
            of: find.byWidgetPredicate((widget) => widget is Ruler),
            matching: text,
          )
          .hitTestable();
      // 12:50 in Istanbul.
      final now = testTime.add(const Duration(minutes: 50));
      await start(tester, now: () => now);
      await tester.tap(onRuler(find.text('5 h')));
      await tester.settle();
      expect(parking.lastSearch.visit.stay, const Duration(hours: 5));

      await tester.tapText('Arrive');
      // Too close to "Now".
      expect(onRuler(find.text('13:00')), findsNothing);
      await tester.tap(onRuler(find.text('14:00')));
      await tester.settle();
      expect(
        parking.lastSearch.visit.arrival,
        testTime.add(const Duration(hours: 2)),
      );
    });

    testWidgets('says when the user arrives and leaves, and on which day', (
      tester,
    ) async {
      Future<void> startAt(Duration wait, {required int minutes}) async {
        final arrival = testTime.add(wait).toIso8601String();
        final results = modaResults.replaceFirst('stay=180', 'stay=$minutes');
        await tester.pumpWidget(const SizedBox());
        await start(tester, address: '$results&arrival=$arrival');
      }

      // It is 12:00.
      await startAt(const Duration(hours: 2), minutes: 180);
      expect(find.text('Arrive'), findsOneWidget);
      expect(find.text('14:00'), findsWidgets);
      expect(find.text('Leave'), findsOneWidget);
      expect(find.text('17:00'), findsOneWidget);

      // One that has passed means now.
      await startAt(const Duration(hours: -2), minutes: 24 * 60);
      expect(find.text('Arrive'), findsOneWidget);
      expect(find.text('Now'), findsOneWidget);
      expect(find.text('Leave tomorrow'), findsOneWidget);

      await startAt(const Duration(hours: 23), minutes: 24 * 60);
      expect(find.text('Arrive tomorrow'), findsOneWidget);
      expect(find.text('Leave in 2 days'), findsOneWidget);
    });

    testWidgets('goes on while a page is open', (tester) async {
      for (final address in [modaResults, modaCarPark(7)]) {
        var now = testTime;
        await start(tester, address: address, now: () => now);
        expect(find.textContaining('15:00').hitTestable(), findsOneWidget);

        tester.binding.handleAppLifecycleStateChanged(.resumed);
        now = now.add(const Duration(minutes: 1));
        await tester.pump(const Duration(minutes: 1));
        await tester.settle();
        expect(find.textContaining('15:01').hitTestable(), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('is the usual one of the user at first', (tester) async {
      await start(
        tester,
        address: modaResults.replaceFirst('&stay=180', ''),
        settings: const Settings(usualStay: Duration(minutes: 30)),
      );

      expect(parking.searches.single.visit.stay, const Duration(minutes: 30));
    });
  });
}
