import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

import '../helpers/app_robot.dart';

void main() {
  group('UcuzParkApp', () {
    testWidgets('starts on the search screen in English', (tester) async {
      await tester.startApp();

      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.text('Cheapest parking in Istanbul'), findsOneWidget);
    });

    testWidgets('uses Turkish when the phone does', (tester) async {
      await tester.startApp(language: 'tr');

      expect(find.text("İstanbul'un en ucuz otoparkları"), findsOneWidget);
    });

    testWidgets('falls back to Turkish for other languages', (tester) async {
      await tester.startApp(language: 'de');

      expect(find.text("İstanbul'un en ucuz otoparkları"), findsOneWidget);
    });

    for (final brightness in Brightness.values) {
      testWidgets('follows the ${brightness.name} system theme', (
        tester,
      ) async {
        await tester.startApp(brightness: brightness);

        final context = tester.element(find.byType(SearchPage));
        expect(Theme.of(context).brightness, brightness);
      });
    }
  });
}
