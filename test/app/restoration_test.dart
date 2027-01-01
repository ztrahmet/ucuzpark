import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/destination/destination_page.dart';
import 'package:ucuzpark/presentation/results/parking_option_card.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

import '../helpers/app_robot.dart';
import '../helpers/car_parks.dart';
import '../helpers/fake_parking_repository.dart';
import '../helpers/mocks.dart';

/// Android closes apps in the background when it needs memory, for example
/// while a maps app is open. The user should not notice.
void main() {
  const moda = Place(name: 'Moda', area: 'Kadıköy', location: GeoPoint(41, 29));
  const search = ParkingSearch(
    destination: moda,
    visit: Visit(stay: Duration(hours: 24)),
    radiusInMeters: 2000,
  );

  late MockPlaceRepository places;
  late FakeParkingRepository parking;

  setUp(() {
    places = MockPlaceRepository();
    parking = FakeParkingRepository(options: [testOption()]);
    when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
  });

  Future<void> start(WidgetTester tester) {
    return tester.startApp(placeRepository: places, parkingRepository: parking);
  }

  Future<void> chooseModa(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'Moda');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.text('Kadıköy'));
    await tester.pumpAndSettle();
  }

  Future<void> openDestinations(WidgetTester tester) async {
    await tester.tap(find.text('Choose a destination'));
    await tester.pumpAndSettle();
  }

  Future<void> fillInSearch(WidgetTester tester) async {
    await openDestinations(tester);
    await chooseModa(tester);
    await tester.scrollTo(find.text('2 km'));
    // Without a frame in between, to see that none of them gets lost.
    await tester.drag(find.byType(Slider), const Offset(800, 0));
    await tester.tap(find.text('2 km'));
    await tester.pumpAndSettle();
  }

  Future<void> expectFilledInSearch(WidgetTester tester) async {
    expect(find.text('Moda'), findsOneWidget);
    await tester.scrollTo(find.text('2 km'));
    expect(find.text('24 hours'), findsOneWidget);
    final radius = tester.widget<SegmentedButton<int>>(
      find.byType(SegmentedButton<int>),
    );
    expect(radius.selected, {2000});
  }

  testWidgets('restores what was chosen on the search page', (tester) async {
    await start(tester);
    await fillInSearch(tester);

    await tester.restartAndRestore();
    await tester.pumpAndSettle();

    await expectFilledInSearch(tester);
  });

  testWidgets('restores the car park with all pages below it', (tester) async {
    await start(tester);
    await fillInSearch(tester);
    await tester.tap(find.text('Find parking'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ParkingOptionCard));
    await tester.pumpAndSettle();

    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.byType(CarParkPage), findsOneWidget);
    expect(parking.searches, {search});
    expect(find.text('Test Otoparkı 7'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ResultsPage), findsOneWidget);
    expect(find.byType(ParkingOptionCard), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await expectFilledInSearch(tester);
  });

  testWidgets('a restored destination page still works', (tester) async {
    await start(tester);
    await openDestinations(tester);

    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.byType(DestinationPage), findsOneWidget);
    await chooseModa(tester);

    expect(find.byType(DestinationPage), findsNothing);
    expect(find.byType(SearchPage), findsOneWidget);
    expect(find.text('Moda'), findsOneWidget);
  });
}
