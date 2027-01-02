import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/app/app.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/data/repositories/settings_repository.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/presentation/design/ruler.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/sheet/sheet.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

import 'car_parks.dart';
import 'fake_map_canvas.dart';
import 'fake_parking_repository.dart';
import 'mocks.dart';

/// The address of the results for Moda, which is at 41.0, 29.0.
const modaResults =
    '/results?lat=41.0&lng=29.0&name=Moda&area=Kad%C4%B1k%C3%B6y&stay=180';

/// The page of a car park above [modaResults].
String modaCarPark(int id) => modaResults.replaceFirst('?', '/$id?');

/// Uses the app like a person, with fake data sources.
extension AppRobot on WidgetTester {
  /// Starts the whole app at an [address] and returns its map. It is
  /// [testTime], unless [now] says something else.
  Future<FakeMapCanvas> startApp({
    String address = '/',
    String language = 'en',
    Brightness brightness = Brightness.light,
    Settings settings = const Settings(),
    ParkingRepository? parking,
    PlaceRepository? places,
    MockLocationService? location,
    MockLinkOpener? links,
    SettingsRepository? settingsRepository,
    FakeMapCanvas? map,
    Connection? connection,
    Now? now,
    bool settle = true,
  }) async {
    platformDispatcher
      ..defaultRouteNameTestValue = address
      ..localesTestValue = [Locale(language)]
      ..platformBrightnessTestValue = brightness;
    addTearDown(platformDispatcher.clearAllTestValues);
    if (view.physicalSize == const Size(2400, 1800)) {
      // That of an ordinary phone.
      view
        ..physicalSize = const Size(390, 844) * 3
        ..devicePixelRatio = 3;
      addTearDown(view.reset);
    }

    final canvas = map ?? FakeMapCanvas();
    await pumpWidget(
      UcuzParkApp(
        parkingRepository: parking ?? FakeParkingRepository(),
        placeRepository: places ?? MockPlaceRepository(),
        settingsRepository: settingsRepository ?? FakeSettingsRepository(),
        settings: settings,
        locationService: location ?? MockLocationService(),
        mapCanvas: canvas,
        linkOpener: links ?? MockLinkOpener(),
        connection: connection ?? Connection(const Stream.empty()),
        now: now ?? () => testTime,
      ),
    );
    await (settle ? pumpAndSettle() : pump());
    return canvas;
  }

  /// Waits until nothing moves and all data has arrived. Ending a stream needs
  /// real time, which does not pass in widget tests otherwise.
  Future<void> settle() async {
    await pumpAndSettle();
    await runAsync(pumpEventQueue);
    await pumpAndSettle();
  }

  Future<void> tapText(String text) async {
    await tap(find.text(text).hitTestable().first);
    await settle();
  }

  /// Taps a button that only has an icon.
  Future<void> tapButton(String label) async {
    await tap(find.bySemanticsLabel(label).hitTestable().first);
    await settle();
  }

  /// Presses the back button of the phone.
  Future<void> pressBack() async {
    await binding.handlePopRoute();
    await settle();
  }

  /// The text in the search field of the page for destinations.
  Future<void> search(String text) async {
    await enterText(find.byType(EditableText), text);
    await pumpAndSettle(const Duration(milliseconds: 400));
  }

  /// Slides the time ruler by some quarters of an hour, to later times if
  /// positive.
  Future<void> slideRuler(int steps) async {
    await drag(
      find.byWidgetPredicate((widget) => widget is Ruler),
      // The first 20 pixels only start the movement.
      Offset(steps * -16.0 - 20 * steps.sign, 0),
    );
    await settle();
  }

  /// How much of the screen the sheet covers.
  double get sheetHeight =>
      widget<Sheet>(find.byType(Sheet)).controller.height.value;

  /// Pulls slowly at [finder], so the sheet does not glide on. The first 20 to
  /// 40 pixels only start the movement.
  Future<TestGesture> pull(Finder finder, double pixels) async {
    final finger = await startGesture(getCenter(finder));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(0, pixels / 10));
      await pump(const Duration(milliseconds: 16));
    }
    return finger;
  }

  /// Scrolls the visible sheet until [finder] is on the screen.
  Future<void> scrollTo(Finder finder) async {
    final sheet = find.descendant(
      of: find.byType(SheetContent).last,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    for (var i = 0; i < 70 && finder.hitTestable().evaluate().isEmpty; i++) {
      // First up to its full height, where less would spring back.
      final pull = Offset(0, i == 0 ? -260 : -80);
      await drag(sheet.first, pull, warnIfMissed: false);
      await settle();
    }
    expect(finder.hitTestable(), findsWidgets);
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
    await (settle ? this.settle() : pump());
  }

  /// Holds the phone sideways, where the sheet is beside the map.
  void useLandscape() {
    view
      ..physicalSize = const Size(844, 390)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  }

  /// Uses a phone that is too short for a whole page.
  void useShortPhone() {
    view
      ..physicalSize = const Size(390, 600)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  }

  /// Uses a small phone with the largest common text size. Texts that do not
  /// fit make the test fail.
  void useSmallPhoneWithLargeText({bool inLandscape = false}) {
    view
      ..physicalSize = inLandscape ? const Size(640, 360) : const Size(320, 568)
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
  }
}
