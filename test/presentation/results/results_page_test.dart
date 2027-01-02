import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/parking/spaces_ring.dart';
import 'package:ucuzpark/presentation/results/time_chooser.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';

void main() {
  late FakeParkingRepository parking;

  setUp(() => parking = FakeParkingRepository(options: [testOption()]));

  Future<FakeMapCanvas> start(
    WidgetTester tester, {
    List<ParkingOption>? options,
    Settings settings = const Settings(),
    String address = modaResults,
    bool settle = true,
  }) {
    if (options != null) parking.options = options;
    return tester.startApp(
      address: address,
      parking: parking,
      settings: settings,
      settle: settle,
    );
  }

  group('a card', () {
    testWidgets('shows price, name, distance, type and free spaces', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await start(tester);

      // On the map too.
      expect(find.text('₺170'), findsNWidgets(2));
      expect(find.text('Test Otoparkı 7'), findsOneWidget);
      expect(find.text('350\u00a0m'), findsOneWidget);
      expect(find.text('Open-air'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('40 of 100 spaces free')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('says why there is no price, and never shows 0', (
      tester,
    ) async {
      await start(
        tester,
        options: [
          testOption(kurus: null),
          testOption(id: 8, kurus: null, hasDetail: false),
          testOption(
            id: 9,
            kurus: null,
            type: CarParkType.onStreet,
            workHours: '08:00-11:00',
            openingStatus: OpeningStatus.closed,
          ),
        ],
      );

      expect(find.text('Price unknown'), findsOneWidget);
      expect(find.text('Price not loaded'), findsOneWidget);
      expect(find.text('No price at this hour'), findsOneWidget);
      expect(find.textContaining('₺0'), findsNothing);
      // On-street parking has no gate that could close.
      expect(find.textContaining('08:00'), findsNothing);
    });

    testWidgets('always says when a car park closes, but not at all if it '
        'never does', (tester) async {
      await start(
        tester,
        options: [
          testOption(),
          testOption(id: 8, workHours: '08:00-23:00'),
          testOption(
            id: 9,
            workHours: '08:00-18:00',
            openAfterLeaving: const Duration(minutes: 30),
          ),
          testOption(
            id: 10,
            workHours: '08:00-17:00',
            openingStatus: OpeningStatus.closesDuringStay,
          ),
        ],
      );
      await tester.scrollTo(find.text('Test Otoparkı 10'));

      TextStyle style(String text) =>
          tester.widget<Text>(find.text(text)).style!;
      expect(find.textContaining('Closes at'), findsNWidgets(3));
      expect(
        style('Closes at 23:00').fontWeight,
        isNot(style('Closes at 18:00').fontWeight),
      );
      expect(
        style('Closes at 18:00').color,
        isNot(style('Closes at 17:00').color),
      );
    });

    testWidgets('says when nobody can get the car for a while', (tester) async {
      await start(
        tester,
        options: [
          testOption(
            workHours: '08:00-23:00',
            openingStatus: OpeningStatus.closedInBetween,
          ),
        ],
      );

      // On the card of the best one, without any warning.
      expect(find.text('Closed 23:00–08:00'), findsOneWidget);
      expect(find.textContaining('Closes at'), findsNothing);
    });

    testWidgets('warns when only few spaces are left', (tester) async {
      await start(tester, options: [testOption(freeSpaces: 4)]);

      expect(find.text('Few left'), findsOneWidget);
    });

    testWidgets('only says why, when nobody can park there', (tester) async {
      await start(
        tester,
        options: [
          testOption(),
          testOption(id: 8, freeSpaces: 0),
          testOption(
            id: 9,
            workHours: '14:00-18:00',
            openingStatus: OpeningStatus.closed,
          ),
        ],
      );

      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Opens at 14:00'), findsOneWidget);
      // Only what helps to decide.
      expect(find.text('Open-air'), findsOneWidget);
    });

    testWidgets('has no free spaces when they do not help to choose', (
      tester,
    ) async {
      await start(
        tester,
        options: [
          // The user arrives later, or nobody counts them.
          testOption(
            isLater: true,
            areFreeSpacesOutdated: true,
            ageOfFreeSpaces: const Duration(hours: 1),
          ),
          testOption(id: 8, freeSpaces: null),
        ],
      );
      expect(find.byType(SpacesRing), findsNothing);
      expect(find.textContaining('Counted'), findsNothing);
    });

    testWidgets('only says how old free spaces are if counting has stopped', (
      tester,
    ) async {
      // All data is old, as the message above the map says.
      await start(tester, options: [testOption(areFreeSpacesOutdated: true)]);
      expect(find.textContaining('ago'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await start(
        tester,
        options: [
          testOption(
            areFreeSpacesOutdated: true,
            ageOfFreeSpaces: const Duration(hours: 1),
          ),
        ],
      );
      expect(find.text('Counted 1 h ago'), findsOneWidget);
    });
  });

  group('Park and Ride', () {
    testWidgets('is offered with its price', (tester) async {
      await start(tester, options: [testOption(hasParkAndRide: true)]);

      expect(find.text('Park and Ride ₺85'), findsOneWidget);
    });

    testWidgets('counts for those who use it', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(
        tester,
        options: [
          testOption(hasParkAndRide: true, kurus: 8500, normalKurus: 17000),
        ],
        settings: const Settings(usesParkAndRide: true),
      );

      expect(parking.searches.single.usesParkAndRide, isTrue);
      expect(find.text('Park and Ride'), findsOneWidget);
      expect(find.text('₺85'), findsNWidgets(2));
      expect(
        tester.widget<Text>(find.text('₺170')).style!.decoration,
        TextDecoration.lineThrough,
      );
      expect(find.bySemanticsLabel(RegExp('instead of ₺170')), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('can show the nearest first', (tester) async {
    await start(tester);
    await tester.tapText('Nearest');
    await tester.pump();

    expect(parking.lastSearch.order, ResultOrder.nearest);
  });

  testWidgets('says when the only good one is farther away', (tester) async {
    await start(tester, options: [testOption(meters: 1400)]);

    expect(
      find.text(
        'No good match within 1\u00a0km. The closest is 1.4\u00a0km away.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('opens a car park and comes back to the same list', (
    tester,
  ) async {
    await start(
      tester,
      options: [for (var id = 1; id <= 12; id++) testOption(id: id)],
    );
    await tester.scrollTo(find.text('Test Otoparkı 9'));
    await tester.tapText('Test Otoparkı 9');
    expect(find.byType(CarParkPage), findsOneWidget);

    await tester.tapButton('Back');
    expect(find.text('Test Otoparkı 9').hitTestable(), findsOneWidget);
  });

  group('loading', () {
    testWidgets('shows that something will come', (tester) async {
      parking
        ..options = null
        ..onLoad = ({required refresh}) => Completer<void>().future;
      await start(tester, settle: false);
      await tester.pump();

      expect(find.byType(Skeleton), findsWidgets);
      expect(find.byType(TimeChooser), findsOneWidget);
    });

    testWidgets('explains an error and can be tried again', (tester) async {
      parking
        ..options = null
        ..onLoad = ({required refresh}) async {
          throw const ServerErrorException(503);
        };
      await start(tester);
      expect(find.text('The service is not available'), findsOneWidget);

      parking.onLoad = ({required refresh}) async {
        parking.options = [testOption()];
      };
      await tester.scrollTo(find.text('Try again'));
      await tester.tapText('Try again');
      expect(find.text('Test Otoparkı 7'), findsOneWidget);
    });

    testWidgets('keeps saved data, says how old it is, and can be tried '
        'again', (tester) async {
      parking
        ..options = [
          testOption(
            dataFrom: testTime.subtract(const Duration(hours: 2, minutes: 5)),
          ),
        ]
        ..onLoad = ({required refresh}) async {
          throw const NoConnectionException();
        };
      await start(tester);
      expect(find.text('Test Otoparkı 7'), findsOneWidget);
      expect(find.text('Offline · 2 h ago'), findsOneWidget);

      parking.onLoad = ({required refresh}) async {};
      await tester.tapText('Try again');
      expect(parking.loads.last, isTrue);
      expect(find.textContaining('Offline'), findsNothing);
    });

    testWidgets('happens again every minute, and after coming back', (
      tester,
    ) async {
      await start(tester);
      expect(parking.loads, hasLength(1));
      await tester.leaveAndReturn();
      expect(parking.loads, hasLength(2));

      await tester.pump(const Duration(minutes: 1));
      await tester.settle();
      expect(parking.loads, hasLength(3));
      expect(parking.loads, everyElement(isFalse));
    });
  });
}
