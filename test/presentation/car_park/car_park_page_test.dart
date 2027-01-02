import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/tariff/tariff.dart';
import 'package:ucuzpark/presentation/car_park/hours_bar.dart';
import 'package:ucuzpark/presentation/car_park/price_card.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/design/message_view.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/mocks.dart';

void main() {
  late FakeParkingRepository parking;
  late MockLinkOpener links;

  setUpAll(() {
    registerFallbackValue(const GeoPoint(0, 0));
    registerFallbackValue(Uri());
  });

  setUp(() {
    parking = FakeParkingRepository();
    links = MockLinkOpener();
  });

  Future<FakeMapCanvas> open(
    WidgetTester tester,
    ParkingOption option, {
    Settings settings = const Settings(),
    bool settle = true,
    String? address,
  }) {
    parking.options ??= [option];
    return tester.startApp(
      address: address ?? modaCarPark(7),
      parking: parking,
      links: links,
      settings: settings,
      settle: settle,
    );
  }

  testWidgets('shows everything about the car park', (tester) async {
    await open(
      tester,
      testOption(longestStay: const Duration(hours: 4), monthlyLira: 3700),
    );

    expect(find.text('Test Otoparkı 7').hitTestable(), findsOneWidget);
    expect(find.text('Same up to 4 h'), findsOneWidget);
    await tester.scrollTo(find.text('Free spaces'));
    expect(find.text('100 spaces'), findsOneWidget);
    await tester.scrollTo(find.text('Open 24 hours'));
    await tester.scrollTo(find.text('₺3,700'));
    expect(find.text('a month, pays off after 10 full days'), findsOneWidget);

    await tester.scrollTo(find.text('Full tariff and address'));
    await tester.tapText('Full tariff and address');
    await tester.scrollTo(find.text('As published by İSPARK'));
    expect(find.text('Test Sokak 1'), findsOneWidget);
    expect(find.text('370,00 ₺'), findsOneWidget);
  });

  testWidgets('shows what other stays cost, and can change to them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, testOption());
    expect(
      tester.getSemantics(find.bySemanticsLabel('Up to 4 h: ₺170')),
      isSemantics(isSelected: true, isButton: true),
    );
    for (final price in ['110', '170', '370']) {
      expect(find.text(price), findsOneWidget);
    }

    await tester.tap(find.bySemanticsLabel('Up to 24 h: ₺370'));
    await tester.settle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Up to 24 h: ₺370')),
      isSemantics(isSelected: true),
    );

    // The results below follow.
    await tester.pressBack();
    expect(parking.lastSearch.visit.stay, const Duration(hours: 24));
    semantics.dispose();
  });

  testWidgets('cannot change to a stay that is too short to choose', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(
      tester,
      testOption(
        priceSteps: const [
          PriceStep(maxMinutes: 10, kurus: 0),
          PriceStep(maxMinutes: 15, kurus: 9000),
          PriceStep(maxMinutes: 1440, kurus: 37000),
        ],
      ),
    );
    final free = find.bySemanticsLabel('Up to 10 min: Free');
    expect(tester.getSemantics(free), isSemantics(hasTapAction: false));
    await tester.tap(free);
    await tester.settle();
    expect(parking.lastSearch.visit.stay, const Duration(hours: 3));

    await tester.tap(find.bySemanticsLabel('Up to 15 min: ₺90'));
    await tester.settle();
    expect(parking.lastSearch.visit.stay, const Duration(minutes: 15));
    semantics.dispose();
  });

  testWidgets('has room for a tariff with a price for every hour', (
    tester,
  ) async {
    await open(
      tester,
      testOption(
        priceSteps: [
          for (var hour = 1; hour <= 24; hour++)
            PriceStep(maxMinutes: hour * 60, kurus: 6000 + hour * 1000),
        ],
      ),
    );

    // The price of the chosen stay of 3 hours is always there.
    expect(find.text('90'), findsOneWidget);
    expect(find.text('100'), findsNothing);
  });

  group('the opening hours', () {
    Future<void> openWith(
      WidgetTester tester, {
      required OpeningStatus status,
      Duration? left,
      CarParkType type = CarParkType.covered,
    }) async {
      await open(
        tester,
        testOption(
          workHours: '08:00-18:00',
          openingStatus: status,
          openAfterLeaving: left,
          type: type,
          kurus: type == CarParkType.onStreet ? null : 17000,
        ),
      );
      await tester.scrollTo(find.byType(HoursBar));
    }

    testWidgets('say what they mean for the visit', (tester) async {
      for (final (status, left, text) in const [
        (OpeningStatus.closesDuringStay, null, 'Closes before you leave'),
        (OpeningStatus.closed, null, 'Closed when you arrive'),
        (OpeningStatus.open, Duration.zero, 'Closes when you leave'),
        (
          OpeningStatus.open,
          Duration(minutes: 26),
          'Closes 26 min after you leave',
        ),
      ]) {
        parking.options = null;
        await openWith(tester, status: status, left: left);
        expect(find.text('Open 08:00–18:00'), findsOneWidget);
        expect(find.text(text), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('say when nobody can get the car', (tester) async {
      await openWith(
        tester,
        status: OpeningStatus.closedInBetween,
        left: const Duration(minutes: 26),
      );
      expect(
        find.text('Closed 18:00–08:00. You cannot get the car then.'),
        findsOneWidget,
      );
      // It closes again after that.
      expect(find.text('Closes 26 min after you leave'), findsOneWidget);
      expect(find.text('Closes before you leave'), findsNothing);
      final bar = tester.widget<HoursBar>(find.byType(HoursBar));
      expect(bar.closedColor, AppColors.light.accent.withValues(alpha: 0.45));
      expect((bar.arrival, bar.stay), (testTime, const Duration(hours: 3)));
    });

    testWidgets('are no warning on the street', (tester) async {
      await openWith(
        tester,
        status: OpeningStatus.closed,
        type: CarParkType.onStreet,
      );
      expect(find.text('Staffed 08:00–18:00'), findsOneWidget);
      expect(find.text('Closed when you arrive'), findsNothing);
      expect(find.text('No price at this hour'), findsOneWidget);
    });
  });

  testWidgets('explains the discount for Park and Ride', (tester) async {
    when(() => links.open(any())).thenAnswer((_) async => true);
    await open(tester, testOption(hasParkAndRide: true));
    await tester.scrollTo(find.text('if you ride on by public transport'));
    expect(find.textContaining('₺85'), findsOneWidget);

    await tester.scrollTo(find.text('How Park and Ride works'));
    await tester.tapText('How Park and Ride works');
    await tester.scrollTo(find.text('Terms of the discount'));
    await tester.tapText('Terms of the discount');
    final link = verify(() => links.open(captureAny())).captured.single as Uri;
    expect(link.host, 'www.istanbulkart.istanbul');
  });

  testWidgets('says below its name where it is, and its type', (tester) async {
    Future<List<double>> placeOf(
      ParkingOption option, {
      String? address,
    }) async {
      parking.options = [option];
      await open(tester, option, address: address);
      final name = tester.getRect(find.text('Test Otoparkı 7').hitTestable());
      final type = tester.getRect(find.text('Covered'));
      expect(type.top, inInclusiveRange(name.bottom, name.bottom + 10));
      return [type.top, tester.getRect(find.byType(PriceCard)).top];
    }

    const covered = CarParkType.covered;
    final far = await placeOf(testOption(type: covered));
    expect(find.text('350\u00a0m in a straight line'), findsOneWidget);

    // Without a destination, nothing takes the place of the distance.
    await tester.pumpWidget(const SizedBox());
    final free = testOption(type: covered, meters: null);
    expect(await placeOf(free, address: '/7'), far);
    expect(find.textContaining('straight line'), findsNothing);
    expect(find.text('100 spaces'), findsOneWidget);
  });

  testWidgets('says which free spaces it knows', (tester) async {
    Future<void> expectLabel(ParkingOption option, String label) async {
      parking.options = [option];
      await open(tester, option);
      await tester.scrollTo(find.text(label));
      await tester.pumpWidget(const SizedBox());
    }

    await expectLabel(testOption(freeSpaces: null), 'Free spaces unknown');
    await expectLabel(testOption(freeSpaces: 0), 'Full');
    await expectLabel(testOption(freeSpaces: 3), 'Few left');
    await expectLabel(testOption(isLater: true), 'Free right now');

    final stopped = testOption(ageOfFreeSpaces: const Duration(hours: 1));
    parking.options = [stopped];
    await open(tester, stopped);
    await tester.scrollTo(find.text('100 spaces · Counted 1 h ago'));
  });

  testWidgets('shows its outline on the map, with the destination', (
    tester,
  ) async {
    const center = GeoPoint(41, 29);
    final place = center.moved(north: 300);
    final map = await open(
      tester,
      testOption(
        location: place,
        outline: [place, place.moved(east: 90), place.moved(north: 40), place],
      ),
    );

    for (final point in [center, place.moved(east: 90)]) {
      final position = map.positionOf(point);
      expect(position.dy, greaterThan(64));
      expect(position.dy, lessThan(844 - map.covered.bottom));
    }
  });

  group('loading', () {
    testWidgets('shows saved data until the latest is there', (tester) async {
      final done = Completer<void>();
      parking.onLoad = ({required refresh}) => done.future;
      await open(tester, testOption(), settle: false);
      await tester.pump();
      expect(find.text('₺170'), findsWidgets);

      parking.options = [testOption(kurus: 20000)];
      done.complete();
      await tester.settle();
      expect(find.text('₺200'), findsWidgets);
    });

    testWidgets('explains an error when nothing is saved', (tester) async {
      parking
        ..options = []
        ..onLoad = ({required refresh}) async {
          throw const NoConnectionException();
        };
      await open(tester, testOption());
      expect(find.text('No connection'), findsOneWidget);

      final done = Completer<void>();
      parking.onLoad = ({required refresh}) => done.future;
      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump();
      // Nobody has to wonder whether the tap did something.
      expect(find.byType(Skeleton), findsWidgets);

      parking.options = [testOption()];
      done.complete();
      await tester.settle();
      expect(find.text('₺170'), findsWidgets);
      expect(find.byType(MessageView), findsNothing);
    });

    testWidgets('keeps saved data after an error', (tester) async {
      parking.onLoad = ({required refresh}) async {
        throw const ServerErrorException(500);
      };
      await open(tester, testOption());

      expect(find.textContaining('Service down'), findsOneWidget);
      expect(find.text('₺170'), findsWidgets);

      // It tries again by itself while the app is open.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      parking.onLoad = ({required refresh}) async {};
      await tester.pump(const Duration(minutes: 1));
      await tester.settle();
      expect(find.textContaining('Service down'), findsNothing);
    });
  });

  group('directions', () {
    testWidgets('open in a maps app', (tester) async {
      when(() => links.openDirections(any(), name: any(named: 'name')))
          .thenAnswer((_) async => true);
      await open(tester, testOption());
      await tester.tapText('Directions');

      verify(
        () => links.openDirections(
          const GeoPoint(41, 29),
          name: 'Test Otoparkı 7',
        ),
      ).called(1);
      expect(find.textContaining('No app on this phone'), findsNothing);
    });

    testWidgets('say when there is no such app', (tester) async {
      when(() => links.openDirections(any(), name: any(named: 'name')))
          .thenAnswer((_) async => false);
      await open(tester, testOption());
      await tester.tapText('Directions');

      expect(
        find.text('No app on this phone can show directions.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });
  });
}
