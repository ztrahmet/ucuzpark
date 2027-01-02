import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/home/home_page.dart';
import 'package:ucuzpark/presentation/search/search_page.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/mocks.dart';

void main() {
  const moda = Place(name: 'Moda', area: 'Kadıköy', location: GeoPoint(41, 29));

  late MockPlaceRepository places;

  setUp(() {
    places = MockPlaceRepository();
    when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
  });

  Future<void> start(WidgetTester tester, {String address = '/search'}) {
    return tester.startApp(address: address, places: places);
  }

  group('the search for a place', () {
    testWidgets('says when nothing was found', (tester) async {
      when(() => places.search('xyz')).thenAnswer((_) async => []);
      await start(tester);
      await tester.search('xyz');

      expect(find.text('No place found'), findsOneWidget);
    });

    testWidgets('can be tried again after an error', (tester) async {
      when(() => places.search('Moda'))
          .thenThrow(const NoConnectionException());
      await start(tester);
      await tester.search('Moda');
      expect(find.text('No connection'), findsOneWidget);

      when(() => places.search('Moda')).thenAnswer((_) async => [moda]);
      await tester.tapText('Try again');
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(find.text('Kadıköy'), findsOneWidget);
    });

    testWidgets('clears the text before it closes', (tester) async {
      await start(tester);
      await tester.search('Moda');
      await tester.tapButton('Close');
      expect(find.byType(SearchPage), findsOneWidget);
      expect(find.text('Tap on the map'), findsOneWidget);

      await tester.tapButton('Close');
      expect(find.byType(SearchPage), findsNothing);
    });

    testWidgets('closes when it is pulled down', (tester) async {
      await start(tester);
      await tester.fling(
        find.text('Tap on the map'),
        const Offset(0, 500),
        2000,
      );
      await tester.settle();

      expect(find.byType(SearchPage), findsNothing);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('can forget recent places', (tester) async {
      places.recent = [moda];
      await start(tester);
      await tester.tapButton('Forget Moda');

      expect(find.text('Moda'), findsNothing);
      expect(places.recent, isEmpty);
    });

    testWidgets('leads to the map to tap a place there', (tester) async {
      await start(tester, address: modaResults.replaceFirst('?', '/search?'));
      await tester.tap(find.text('Tap on the map'));
      await tester.settle();

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('Tap where you want to go'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('can paste a text', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': 'Moda'},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      await start(tester);
      await tester.longPress(find.byType(EditableText));
      await tester.settle();
      await tester.tapText('Paste');
      await tester.pumpAndSettle(const Duration(milliseconds: 400));

      expect(find.text('Kadıköy'), findsOneWidget);
    });
  });
}
