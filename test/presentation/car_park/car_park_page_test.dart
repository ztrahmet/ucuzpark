import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/car_park/car_park_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/mocks.dart';

void main() {
  late FakeParkingRepository parking;
  late MockLinkOpener links;

  setUp(() {
    parking = FakeParkingRepository();
    links = MockLinkOpener();
  });

  /// Loading fails, but [known] is there, if not null.
  void goOffline(ApiException error, {ParkingOption? known}) {
    parking
      ..options = known == null ? null : [known]
      ..onLoad = ({required refresh}) async => throw error;
  }

  void goOnline(ParkingOption latest) {
    parking.onLoad = ({required refresh}) async => parking.options = [latest];
  }

  Future<void> openPage(
    WidgetTester tester, {
    String language = 'en',
    ParkingSearch search = testSearch,
  }) async {
    await tester.pumpPage(
      CarParkPage(carParkId: 7, search: search),
      language: language,
      parkingRepository: parking,
      linkOpener: links,
    );
  }

  /// Scrolls to [finder] and checks that it is there.
  Future<void> expectOnPage(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 100);
    expect(finder, findsOneWidget);
  }

  group('CarParkPage', () {
    testWidgets('shows everything about the car park', (tester) async {
      final option = testOption(freeSpaces: 12);
      goOnline(option);
      await openPage(tester);
      await tester.pumpAndSettle();

      expect(find.text('Test Otoparkı 7'), findsOneWidget);
      expect(find.text('Open-air car park'), findsOneWidget);
      expect(find.text('₺170'), findsOneWidget);
      expect(
        find.text('Estimated total for 3 hours if you arrive now'),
        findsOneWidget,
      );
      expect(find.text('12 of 100 spaces free'), findsOneWidget);
      // 09:00 UTC.
      expect(find.text('Updated Jun 15 12:00'), findsOneWidget);
      await expectOnPage(tester, find.text('Open 24 hours'));
      await expectOnPage(tester, find.text('Test Sokak 1'));
      await expectOnPage(tester, find.text('350 m in a straight line'));
      await expectOnPage(tester, find.text('0-1 Saat'));
      await expectOnPage(tester, find.text('110,00 ₺'));
      await expectOnPage(tester, find.text('Tam Gün'));
    });

    testWidgets('shows saved data while the latest is loading', (tester) async {
      final loading = Completer<void>();
      parking
        ..options = [testOption(freeSpaces: 12)]
        ..onLoad = ({required refresh}) => loading.future;

      await openPage(tester);
      await tester.pump();
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('12 of 100 spaces free'), findsOneWidget);

      parking.options = [testOption(freeSpaces: 3)];
      loading.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('3 of 100 spaces free'), findsOneWidget);
    });

    testWidgets('warns about old free spaces and closing time', (tester) async {
      final option = testOption(
        areFreeSpacesOutdated: true,
        workHours: '08:00-18:00',
        openingStatus: OpeningStatus.closesDuringStay,
      );
      goOnline(option);
      await openPage(tester);
      await tester.pumpAndSettle();

      await expectOnPage(tester, find.text('Free spaces may be out of date.'));
      await expectOnPage(
        tester,
        find.text('Closes before your stay ends (08:00-18:00)'),
      );
    });

    testWidgets('says that the user arrives later', (tester) async {
      goOnline(testOption(freeSpaces: 12));
      final later = DateTime.now().add(const Duration(hours: 5));
      await openPage(
        tester,
        search: ParkingSearch(
          destination: testSearch.destination,
          visit: Visit(stay: const Duration(hours: 3), arrival: later),
          radiusInMeters: 1000,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Arrival: To'), findsOneWidget);
      expect(find.textContaining('may have changed when'), findsOneWidget);
    });

    testWidgets('says how long parking is free', (tester) async {
      goOnline(testOption(freeMinutes: 15));
      await openPage(tester);
      await tester.pumpAndSettle();

      expect(find.text('The first 15 minutes are free.'), findsOneWidget);
    });

    testWidgets('does not date unknown free spaces', (tester) async {
      goOnline(testOption(freeSpaces: null));
      await openPage(tester);
      await tester.pumpAndSettle();

      expect(find.text('Free spaces unknown'), findsOneWidget);
      expect(find.textContaining('Updated'), findsNothing);
    });

    testWidgets('explains an unknown price', (tester) async {
      final option = testOption(kurus: null);
      goOnline(option);
      await openPage(tester);
      await tester.pumpAndSettle();

      expect(find.text('Price unknown'), findsOneWidget);
    });

    testWidgets('keeps saved data after an error and can try again', (
      tester,
    ) async {
      final option = testOption(hasDetail: false, kurus: null);
      goOffline(const NoConnectionException(), known: option);
      await openPage(tester);
      await tester.pumpAndSettle();
      expect(find.text('No connection'), findsOneWidget);
      expect(
        find.text('Showing saved data from Jun 15 12:00.'),
        findsOneWidget,
      );
      expect(find.text('Price not loaded'), findsOneWidget);

      goOnline(testOption());
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('No connection'), findsNothing);
      expect(find.text('₺170'), findsOneWidget);
    });

    testWidgets('is up to date after coming back to the app', (tester) async {
      final option = testOption(freeSpaces: 12);
      goOnline(option);
      await openPage(tester);
      await tester.pumpAndSettle();
      goOnline(testOption(freeSpaces: 3));

      await tester.leaveAndReturn();

      expect(find.text('3 of 100 spaces free'), findsOneWidget);
    });

    testWidgets('explains an error when nothing is saved', (tester) async {
      goOffline(const NoConnectionException());
      await openPage(tester);
      await tester.pumpAndSettle();
      expect(find.text('No connection'), findsOneWidget);
      expect(find.text('Directions'), findsNothing);

      goOnline(testOption());
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Directions'), findsOneWidget);
    });

    testWidgets('opens directions in a maps app', (tester) async {
      final option = testOption();
      goOnline(option);
      Future<bool> openDirections() => links.openDirections(
        option.carPark.location,
        name: 'Test Otoparkı 7',
      );
      when(openDirections).thenAnswer((_) async => true);
      await openPage(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Directions'));
      await tester.pumpAndSettle();
      verify(openDirections).called(1);
      expect(find.byType(SnackBar), findsNothing);

      when(openDirections).thenAnswer((_) async => false);
      await tester.tap(find.text('Directions'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No app on this phone'), findsOneWidget);
    });

    for (final language in ['en', 'tr']) {
      testWidgets('fits a small phone with large $language text', (
        tester,
      ) async {
        tester.useSmallPhoneWithLargeText();
        final option = testOption(
          kurus: 125050,
          workHours: '08:00-18:00',
          openingStatus: OpeningStatus.closed,
        );
        goOffline(const ServerErrorException(500), known: option);
        await openPage(tester, language: language);
        await tester.pumpAndSettle();

        await expectOnPage(tester, find.text('Tam Gün'));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
