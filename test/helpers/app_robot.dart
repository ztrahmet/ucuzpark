import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/app/app.dart';

import 'fake_map_tiles.dart';
import 'mocks.dart';

/// Starts the whole app with fake data sources.
extension AppRobot on WidgetTester {
  Future<void> startApp({
    String language = 'en',
    Brightness brightness = Brightness.light,
    MockParkingRepository? parkingRepository,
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
        parkingRepository: parkingRepository ?? MockParkingRepository(),
        placeRepository: placeRepository ?? MockPlaceRepository(),
        locationService: locationService ?? MockLocationService(),
        mapTiles: const FakeMapTiles(),
        linkOpener: linkOpener ?? MockLinkOpener(),
      ),
    );
    await pumpAndSettle();
  }

  /// Uses a small phone with the largest common text size. Texts that do not
  /// fit make the test fail.
  void useSmallPhoneWithLargeText() {
    view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
  }
}
