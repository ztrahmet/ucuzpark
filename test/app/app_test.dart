import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/app/app.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

void main() {
  Future<void> startApp(
    WidgetTester tester, {
    String language = 'en',
    Brightness brightness = Brightness.light,
  }) async {
    tester.platformDispatcher
      ..localesTestValue = [Locale(language)]
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(const UcuzParkApp());
    await tester.pumpAndSettle();
  }

  group('UcuzParkApp', () {
    testWidgets('starts on the search screen in English', (tester) async {
      await startApp(tester);

      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.text('Cheapest parking in Istanbul'), findsOneWidget);
    });

    testWidgets('uses Turkish when the phone does', (tester) async {
      await startApp(tester, language: 'tr');

      expect(find.text("İstanbul'un en ucuz otoparkları"), findsOneWidget);
    });

    testWidgets('falls back to Turkish for other languages', (tester) async {
      await startApp(tester, language: 'de');

      expect(find.text("İstanbul'un en ucuz otoparkları"), findsOneWidget);
    });

    for (final brightness in Brightness.values) {
      testWidgets('follows the ${brightness.name} system theme', (
        tester,
      ) async {
        await startApp(tester, brightness: brightness);

        final context = tester.element(find.byType(SearchPage));
        expect(Theme.of(context).brightness, brightness);
      });
    }
  });
}
