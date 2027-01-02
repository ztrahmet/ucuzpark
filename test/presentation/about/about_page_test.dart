import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/presentation/about/about_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/mocks.dart';

void main() {
  const address = '/settings/about';
  late MockLinkOpener links;

  setUpAll(() => registerFallbackValue(Uri()));

  setUp(() {
    links = MockLinkOpener();
    when(() => links.open(any())).thenAnswer((_) async => true);
  });

  for (final language in ['en', 'tr']) {
    testWidgets('gives the required credits in $language', (tester) async {
      await tester.startApp(address: address, language: language);

      await tester.scrollTo(
        find.text(
          'Atıf 4.0 Uluslararası (CC BY 4.0) kapsamında lisanslanan kamu '
          'sektörü bilgilerini içerir.',
        ),
      );
      await tester.scrollTo(find.textContaining('OpenFreeMap'));
      final credit = find.textContaining('OpenFreeMap');
      final text = tester.widget<Text>(credit).data!;
      expect(text, contains('© OpenMapTiles'));
      expect(text, contains('© OpenStreetMap'));
      expect(text, contains('Photon'));
    });
  }

  testWidgets('links to the licences and to map corrections', (tester) async {
    await tester.startApp(address: address, links: links);
    for (final text in [
      'Data licence',
      'Map licence',
      'Report a map mistake',
    ]) {
      await tester.scrollTo(find.text(text));
      await tester.tapText(text);
    }

    expect(find.text('This link could not be opened.'), findsNothing);
    final opened = verify(() => links.open(captureAny())).captured;
    expect(opened.map((link) => '$link'), [
      'https://data.ibb.gov.tr/license',
      'https://www.openstreetmap.org/copyright',
      'https://www.openstreetmap.org/fixthemap',
    ]);
  });

  testWidgets('says when a link cannot be opened', (tester) async {
    when(() => links.open(any())).thenAnswer((_) async => false);
    await tester.startApp(links: links);
    await tester.tap(find.text('© OpenMapTiles © OpenStreetMap'));
    await tester.settle();

    expect(find.text('This link could not be opened.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('shows all licences in alphabetical order', (tester) async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    LicenseRegistry.addLicense(() async* {
      yield const LicenseEntryWithLineBreaks(['b', 'A'], 'Free to use.');
    });
    await tester.startApp(address: address);
    await tester.scrollTo(find.text('Open-source licences'));
    await tester.tapText('Open-source licences');

    expect(
      tester.getTopLeft(find.text('A')).dy,
      lessThan(tester.getTopLeft(find.text('b')).dy),
    );
    await tester.tapText('b');
    expect(find.text('Free to use.'), findsOneWidget);
  });

  test('the shown version is the one in pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec, contains('version: ${AboutPage.version}+'));
  });
}
