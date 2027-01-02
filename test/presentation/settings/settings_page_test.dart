import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/settings.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/main/top_bar.dart';
import 'package:ucuzpark/presentation/settings/language_page.dart';
import 'package:ucuzpark/presentation/settings/settings_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/car_parks.dart';
import '../../helpers/fake_map_canvas.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/mocks.dart';

void main() {
  late FakeSettingsRepository repository;
  late FakeParkingRepository parking;

  setUp(() {
    repository = FakeSettingsRepository();
    parking = FakeParkingRepository(options: [testOption()]);
  });

  Future<FakeMapCanvas> open(
    WidgetTester tester, {
    String address = '/settings',
  }) {
    return tester.startApp(
      address: address,
      parking: parking,
      settingsRepository: repository,
    );
  }

  AppColors colors(WidgetTester tester) {
    return tester.element(find.byType(SettingsPage)).colors;
  }

  group('the settings', () {
    testWidgets('change the usual stay, and with it an open search', (
      tester,
    ) async {
      await open(
        tester,
        address: modaResults
            .replaceFirst('?', '/settings?')
            .replaceFirst('&stay=180', ''),
      );
      expect(find.text('2 h').hitTestable(), findsOneWidget);
      await tester.tapButton('Longer');

      expect(repository.settings.usualStay, const Duration(hours: 3));
      await tester.tapButton('Close');
      expect(parking.lastSearch.visit.stay, const Duration(hours: 3));
    });

    testWidgets('cannot go beyond the shortest stay', (tester) async {
      await open(tester);
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.bySemanticsLabel('Shorter'));
        await tester.settle();
      }

      expect(repository.settings.usualStay, const Duration(minutes: 15));
    });

    testWidgets('turn Park and Ride on and off', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      final row = find.bySemanticsLabel(RegExp('I use Park and Ride'));
      expect(
        tester.getSemantics(row),
        isSemantics(isToggled: false, hasTapAction: true),
      );

      await tester.tap(row);
      await tester.settle();
      expect(repository.settings.usesParkAndRide, isTrue);
      expect(tester.getSemantics(row), isSemantics(isToggled: true));
      semantics.dispose();
    });

    testWidgets('change the theme at once', (tester) async {
      await open(tester);
      expect(colors(tester), AppColors.light);

      await tester.tapText('Dark');
      expect(colors(tester), AppColors.dark);
      expect(repository.settings.theme, ThemeChoice.dark);

      await tester.tapText('Light');
      expect(colors(tester), AppColors.light);
    });

    testWidgets('follow the theme of the phone by default', (tester) async {
      await open(tester);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.settle();

      expect(colors(tester), AppColors.dark);
    });

    testWidgets('give the map its own theme', (tester) async {
      final map = await open(tester);
      await tester.tap(find.text('Dark').last);
      await tester.settle();
      expect(repository.settings.mapTheme, MapThemeChoice.dark);
      expect(map.colors, AppColors.dark);
      expect(colors(tester), AppColors.light);
      // The buttons on the map belong to it.
      await tester.tapButton('Close');
      expect(tester.element(find.byType(TopBar)).colors, AppColors.dark);

      await tester.tapButton('Settings');
      await tester.tapText('Language');
      await tester.tapText('English');
      expect(repository.settings.mapTheme, MapThemeChoice.dark);
      await tester.pressBack();
      await tester.tapText('App');
      expect(map.colors, AppColors.light);
    });

    testWidgets('change the language at once, on its own page', (tester) async {
      await open(tester);
      await tester.tapText('Language');
      await tester.tapText('Türkçe');
      expect(find.text('Dil').hitTestable(), findsOneWidget);
      expect(repository.settings.language, 'tr');
      // The only check mark.
      final check = find.byWidgetPredicate(
        (widget) => widget is AppIcon && widget.icon == AppIcons.check,
      );
      expect(
        tester.getCenter(check).dy,
        tester.getCenter(find.text('Türkçe').hitTestable()).dy,
      );

      await tester.pressBack();
      expect(find.text('Türkçe').hitTestable(), findsOneWidget);
      await tester.tapText('Dil');
      await tester.tapText('Telefon');
      expect(find.text('Language').hitTestable(), findsOneWidget);
      expect(repository.settings.language, isNull);
    });

    testWidgets('offer every language of the app', (tester) async {
      await open(tester, address: '/settings/language');
      for (final locale in AppLocalizations.supportedLocales) {
        final name = LanguagePage.nameOf(
          locale.languageCode,
          tester.element(find.byType(LanguagePage)).l10n,
        );
        expect(find.text(name), findsOneWidget);
        expect(name, isNot('Phone'));
      }
    });
  });
}
