import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

import '../helpers/app_robot.dart';
import '../helpers/car_parks.dart';
import '../helpers/fake_parking_repository.dart';
import '../helpers/mocks.dart';

/// Checks every page for people who see, hear or move differently.
void main() {
  const moda = Place(name: 'Moda', area: 'Kadıköy', location: GeoPoint(41, 29));
  const center = GeoPoint(41, 29);

  late FakeParkingRepository parking;
  late MockPlaceRepository places;

  setUp(() {
    parking =
        FakeParkingRepository(
            options: [
              testOption(
                hasParkAndRide: true,
                kurus: 8500,
                normalKurus: 17000,
                monthlyLira: 4500,
                workHours: '08:00-18:00',
                openAfterLeaving: const Duration(minutes: 30),
                freeSpaces: 3,
                location: center.moved(north: 600),
              ),
              testOption(
                id: 8,
                workHours: '08:00-18:00',
                openingStatus: OpeningStatus.closesDuringStay,
                location: center.moved(north: -600, east: 300),
              ),
              testOption(
                id: 9,
                kurus: null,
                type: CarParkType.onStreet,
                openingStatus: OpeningStatus.closed,
                workHours: '08:00-11:00',
                freeSpaces: null,
                location: center.moved(east: -600),
              ),
              testOption(
                id: 10,
                freeSpaces: 0,
                location: center.moved(east: 500),
              ),
            ],
          )
          ..onLoad = ({required refresh}) async {
            throw const NoConnectionException();
          };
    places = MockPlaceRepository()..recent = [moda];
    when(() => places.search(any())).thenAnswer((_) async => [moda]);
  });

  /// The address of each page, and what to do there first.
  final pages =
      <
        String,
        (String, Future<void> Function(WidgetTester, AppLocalizations)?)
      >{
        'start': ('/', null),
        'search': ('/search', null),
        'found places': ('/search', (tester, _) => tester.search('Moda')),
        'results': (modaResults, null),
        'pulled up results': (
          modaResults,
          (tester, _) => tester.scrollTo(find.text('Test Otoparkı 10')),
        ),
        'car park': (modaCarPark(7), null),
        'pulled up car park': (
          modaCarPark(7),
          (tester, l10n) async {
            await tester.scrollTo(find.text(l10n.parkAndRideHow));
            await tester.tapText(l10n.parkAndRideHow);
            await tester.scrollTo(find.text(l10n.parkAndRideTerms));
          },
        ),
        'settings': ('/settings', null),
        'language': ('/settings/language', null),
        'about': ('/settings/about', null),
      };

  Future<void> open(
    WidgetTester tester,
    String name, {
    Brightness theme = Brightness.light,
    String language = 'en',
  }) async {
    final (address, prepare) = pages[name]!;
    await tester.startApp(
      address: address,
      brightness: theme,
      language: language,
      parking: parking,
      places: places,
      settings: const Settings(usesParkAndRide: true),
    );
    await prepare?.call(tester, lookupAppLocalizations(Locale(language)));
  }

  for (final name in pages.keys) {
    testWidgets('the page "$name" can be read and tapped', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final theme in Brightness.values) {
        await open(tester, name, theme: theme);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(const _TextContrast()));
        await tester.pumpWidget(const SizedBox());
      }
      semantics.dispose();
    });

    testWidgets('the page "$name" fits a small phone with large text', (
      tester,
    ) async {
      for (final language in ['en', 'tr']) {
        for (final inLandscape in [false, true]) {
          tester.useSmallPhoneWithLargeText(inLandscape: inLandscape);
          await open(tester, name, language: language);
          expect(
            tester.takeException(),
            isNull,
            reason: '$language, landscape: $inLandscape',
          );
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  }

  testWidgets('pages stay clear of the camera in landscape', (tester) async {
    const camera = 48.0;
    tester.view
      ..physicalSize = const Size(900, 400)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(left: camera)
      ..viewPadding = const FakeViewPadding(left: camera);
    addTearDown(tester.view.reset);

    for (final name in ['start', 'search', 'results', 'car park', 'settings']) {
      await open(tester, name);
      final page = find.byType(SheetContent).last;
      // The sheet is beside the map.
      expect(tester.getSize(page).width, 440 + camera);
      final texts = find.descendant(of: page, matching: find.byType(Text));
      for (final element in texts.hitTestable().evaluate()) {
        final text = tester.getRect(find.byWidget(element.widget).first);
        expect(text.left, greaterThanOrEqualTo(camera), reason: '$element');
        expect(text.right, lessThanOrEqualTo(440 + camera));
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('everything stays clear of the navigation bar', (tester) async {
    const bar = 48.0;
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(bottom: bar)
      ..viewPadding = const FakeViewPadding(bottom: bar);
    addTearDown(tester.view.reset);

    await open(tester, 'start');
    expect(tester.getBottomLeft(find.text('Near me')).dy, lessThan(844 - bar));
    await tester.pumpWidget(const SizedBox());
    await open(tester, 'car park');
    expect(
      tester.getBottomLeft(find.text('Directions')).dy,
      lessThan(844 - bar),
    );
  });

  testWidgets('pages have a name and headings', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, 'settings');

    expect(
      tester.getSemantics(find.text('Settings').hitTestable()),
      isSemantics(isHeader: true),
    );
    expect(
      find.semantics.byPredicate((node) {
        final data = node.getSemanticsData();
        return data.flagsCollection.namesRoute && data.label == 'Settings';
      }),
      findsOne,
    );

    await tester.pumpWidget(const SizedBox());
    await open(tester, 'about');
    expect(
      tester.getSemantics(find.text('Privacy')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('pages below are not read aloud', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, 'car park');

    expect(find.semantics.byLabel('Cheapest'), findsNothing);
    semantics.dispose();
  });

  test('the map credit has enough contrast', () {
    for (final colors in AppColors.values) {
      final (ink, map) = (
        colors.ink.computeLuminance(),
        colors.map.computeLuminance(),
      );
      expect((max(ink, map) + 0.05) / (min(ink, map) + 0.05), greaterThan(7));
    }
  });

  testWidgets('messages are read aloud', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, 'results');

    expect(
      tester.getSemantics(find.textContaining('Offline')),
      isSemantics(isLiveRegion: true),
    );

    final location = MockLocationService();
    when(location.findCurrentLocation)
        .thenThrow(const LocationException(LocationProblem.notFound));
    await tester.pumpWidget(const SizedBox());
    await tester.startApp(location: location);
    await tester.tapText('Near me');
    expect(
      tester.getSemantics(find.text('Your location could not be found.')),
      isSemantics(isLiveRegion: true),
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
    semantics.dispose();
  });

  testWidgets('nothing moves for those who turned that off', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await open(tester, 'start');
    await tester.tap(find.text('Where to?'));
    await tester.pump();
    await tester.pump();

    expect(tester.getTopLeft(find.byType(EditableText)).dy, lessThan(100));
  });
}

/// The guideline for contrast, without the credit on the map. Its letters are
/// too thin for the measurement, so another test compares its colors.
class const _TextContrast() extends MinimumTextContrastGuideline {
  @override
  bool shouldSkipNode(SemanticsData data) {
    return super.shouldSkipNode(data) || data.label.contains('OpenMapTiles');
  }
}
