import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_results.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/about/about_page.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';
import 'package:ucuzpark/presentation/destination/destination_map_page.dart';
import 'package:ucuzpark/presentation/destination/destination_page.dart';
import 'package:ucuzpark/presentation/results/results_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

import '../helpers/app_robot.dart';
import '../helpers/car_parks.dart';
import '../helpers/mocks.dart';

/// Checks every screen against the accessibility guidelines of Android: large
/// enough buttons, a label for each of them, and enough contrast.
void main() {
  final soonClosed = testOption(
    id: 1,
    areFreeSpacesOutdated: true,
    workHours: '08:00-18:00',
    openingStatus: OpeningStatus.closesDuringStay,
  );
  final full = testOption(id: 2, freeSpaces: 0, kurus: null);
  const noConnection = NoConnectionException();

  late MockParkingRepository parking;
  late MockPlaceRepository places;

  setUp(() {
    parking = MockParkingRepository();
    places = MockPlaceRepository();
    when(() => parking.findParking(testSearch)).thenAnswer(
      (_) async => testResults([soonClosed, full], error: noConnection),
    );
    when(
      () => parking.refreshOption(soonClosed, testSearch),
    ).thenThrow(noConnection);
    when(() => places.search(any())).thenAnswer(
      (_) async => const [
        Place(name: 'Moda', area: 'Kadıköy', location: GeoPoint(41, 29)),
      ],
    );
  });

  Future<void> typePlace(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'Moda');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
  }

  Future<void> showMap(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Show map'));
    await tester.pumpAndSettle();
  }

  final screens =
      <String, (Widget, Future<void> Function(WidgetTester tester)?)>{
        'search': (const SearchPage(), null),
        'destination': (const DestinationPage(), null),
        'found places': (const DestinationPage(), typePlace),
        'destination map': (const DestinationMapPage(), null),
        'results': (const ResultsPage(search: testSearch), null),
        'results map': (const ResultsPage(search: testSearch), showMap),
        'car park': (
          CarParkPage(arguments: (option: soonClosed, search: testSearch)),
          null,
        ),
        'about': (const AboutPage(), null),
      };

  for (final MapEntry(key: name, value: (page, prepare)) in screens.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('$name screen in ${brightness.name} theme', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpPage(
          page,
          brightness: brightness,
          parkingRepository: parking,
          placeRepository: places,
        );
        await tester.pumpAndSettle();
        await prepare?.call(tester);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  }

  testWidgets('titles are headings', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpPage(const SearchPage());

    expect(
      tester.getSemantics(find.text('How long will you stay?')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('the map credit is large enough to tap', (tester) async {
    await tester.pumpPage(const DestinationMapPage());

    final credit = find.ancestor(
      of: find.textContaining('OpenStreetMap'),
      matching: find.byType(GestureDetector),
    );
    expect(tester.getSize(credit.first).height, greaterThanOrEqualTo(48));
  });

  testWidgets('loading is read aloud', (tester) async {
    when(
      () => parking.findParking(testSearch),
    ).thenAnswer((_) => Completer<ParkingResults>().future);
    await tester.pumpPage(
      const ResultsPage(search: testSearch),
      parkingRepository: parking,
    );

    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });
}
