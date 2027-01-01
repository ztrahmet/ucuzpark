import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/presentation/about/about_page.dart';
import 'package:ucuzpark/presentation/about/app_info.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockLinkOpener links;

  setUpAll(() => registerFallbackValue(Uri()));

  setUp(() {
    links = MockLinkOpener();
    when(() => links.open(any())).thenAnswer((_) async => true);
  });

  group('AboutPage', () {
    testWidgets('opens from the search page', (tester) async {
      await tester.startApp();

      await tester.tap(find.byTooltip('About'));
      await tester.pumpAndSettle();

      expect(find.byType(AboutPage), findsOneWidget);
    });

    for (final language in ['en', 'tr']) {
      testWidgets('gives the required credits in $language', (tester) async {
        await tester.pumpPage(const AboutPage(), language: language);

        expect(find.textContaining('İBB Açık Veri Portalı'), findsOneWidget);
        expect(
          find.text(
            'Atıf 4.0 Uluslararası (CC BY 4.0) kapsamında lisanslanan '
            'kamu sektörü bilgilerini içerir.',
          ),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.textContaining('© OpenStreetMap'),
          100,
        );
        expect(find.textContaining('Photon'), findsWidgets);
      });

      testWidgets('fits a small phone with large $language text', (
        tester,
      ) async {
        tester.useSmallPhoneWithLargeText();
        await tester.pumpPage(const AboutPage(), language: language);

        await tester.scrollUntilVisible(find.byType(OutlinedButton), 200);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('links to the licences and to map corrections', (tester) async {
      await tester.pumpPage(const AboutPage(), linkOpener: links);

      for (final (label, link) in const [
        ('Data licence', 'https://data.ibb.gov.tr/license'),
        ('Map licence', 'https://www.openstreetmap.org/copyright'),
        ('Report a map mistake', 'https://www.openstreetmap.org/fixthemap'),
      ]) {
        await tester.scrollUntilVisible(find.text(label), 100);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        verify(() => links.open(Uri.parse(link))).called(1);
      }
    });

    testWidgets('says when a link cannot be opened', (tester) async {
      when(() => links.open(any())).thenAnswer((_) async => false);
      await tester.pumpPage(const AboutPage(), linkOpener: links);

      await tester.tap(find.text('Data licence'));
      await tester.pumpAndSettle();

      expect(find.text('This link could not be opened.'), findsOneWidget);
    });
  });

  test('the shown version is the one in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec, contains('\nversion: ${AppInfo.version}+'));
  });
}
