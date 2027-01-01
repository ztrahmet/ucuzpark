import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/app/app.dart';
import 'package:ucuzpark/app/app_theme.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/l10n/l10n.dart';

import 'fake_map_tiles.dart';
import 'fake_parking_repository.dart';
import 'mocks.dart';

/// Starts the whole app with fake data sources.
extension AppRobot on WidgetTester {
  Future<void> startApp({
    String language = 'en',
    Brightness brightness = Brightness.light,
    FakeParkingRepository? parkingRepository,
    MockPlaceRepository? placeRepository,
    MockLocationService? locationService,
    MockLinkOpener? linkOpener,
  }) async {
    platformDispatcher
      ..localesTestValue = [Locale(language)]
      ..platformBrightnessTestValue = brightness;
    addTearDown(platformDispatcher.clearAllTestValues);

    await pumpWidget(
      UcuzParkApp(
        parkingRepository: parkingRepository ?? FakeParkingRepository(),
        placeRepository: placeRepository ?? MockPlaceRepository(),
        locationService: locationService ?? MockLocationService(),
        mapTiles: const FakeMapTiles(),
        linkOpener: linkOpener ?? MockLinkOpener(),
      ),
    );
    await pumpAndSettle();
  }

  /// Shows only [page], with the parts of the app that it needs.
  Future<void> pumpPage(
    Widget page, {
    String language = 'en',
    Brightness brightness = Brightness.light,
    FakeParkingRepository? parkingRepository,
    MockPlaceRepository? placeRepository,
    MockLinkOpener? linkOpener,
  }) {
    return pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<ParkingRepository>.value(
            value: parkingRepository ?? FakeParkingRepository(),
          ),
          RepositoryProvider<PlaceRepository>.value(
            value: placeRepository ?? MockPlaceRepository(),
          ),
          RepositoryProvider<LocationService>.value(
            value: MockLocationService(),
          ),
          RepositoryProvider<MapTiles>.value(value: const FakeMapTiles()),
          RepositoryProvider<LinkOpener>.value(
            value: linkOpener ?? MockLinkOpener(),
          ),
        ],
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: page,
        ),
      ),
    );
  }

  /// Moves the slider for the stay or, as the last one, for the radius.
  Future<void> dragSlider({required bool ofStay, required double by}) async {
    final sliders = find.byType(Slider);
    await drag(ofStay ? sliders.first : sliders.last, Offset(by, 0));
  }

  /// Scrolls the page until [finder] can be tapped.
  Future<void> scrollTo(Finder finder) async {
    await scrollUntilVisible(
      finder,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await ensureVisible(finder);
    await pumpAndSettle();
  }

  /// Switches to another app and comes back. With [settle], this waits until
  /// the page has finished loading.
  Future<void> leaveAndReturn({bool settle = true}) async {
    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(binding.handleAppLifecycleStateChanged);
    await (settle ? pumpAndSettle() : pump());
  }

  /// Uses a small phone with the largest common text size. Texts that do not
  /// fit make the test fail.
  void useSmallPhoneWithLargeText({bool inLandscape = false}) {
    view
      ..physicalSize = inLandscape ? const Size(568, 320) : const Size(320, 568)
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
  }
}
