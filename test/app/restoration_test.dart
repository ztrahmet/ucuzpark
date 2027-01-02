import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/home/home_page.dart';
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

  late MockPlaceRepository places;
  late FakeParkingRepository parking;

  setUp(() {
    places = MockPlaceRepository();
    parking = FakeParkingRepository(options: [testOption()]);
    when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
  });

  Future<void> closeAndRestore(WidgetTester tester) async {
    await tester.restartAndRestore();
    await tester.settle();
  }

  testWidgets('restores the car park with everything that was chosen', (
    tester,
  ) async {
    await tester.startApp(places: places, parking: parking);
    await tester.tapText('Where to?');
    await tester.search('Moda');
    await tester.tapText('Kadıköy');
    await tester.slideRuler(90);
    await tester.tapText('Nearest');
    await tester.tapText('Test Otoparkı 7');

    await closeAndRestore(tester);
    expect(find.byType(CarParkPage), findsOneWidget);
    expect(find.text('Test Otoparkı 7').hitTestable(), findsOneWidget);
    expect(
      parking.lastSearch,
      const ParkingSearch(
        destination: moda,
        visit: Visit(stay: Duration(hours: 24)),
        radiusInMeters: 1000,
        order: ResultOrder.nearest,
      ),
    );

    await tester.pressBack();
    expect(find.byType(ResultsPage), findsOneWidget);
    await tester.pressBack();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('a restored search page still works', (tester) async {
    await tester.startApp(places: places, parking: parking);
    await tester.tapText('Where to?');

    await closeAndRestore(tester);
    expect(find.byType(SearchPage), findsOneWidget);
    await tester.search('Moda');
    await tester.tapText('Kadıköy');
    expect(find.byType(ResultsPage), findsOneWidget);
  });
}
