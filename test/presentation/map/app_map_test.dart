import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';

import '../../helpers/app_robot.dart';
import '../../helpers/mocks.dart';

void main() {
  const center = GeoPoint(41, 29);
  late MockLinkOpener links;

  setUp(() => links = MockLinkOpener());

  Future<void> showMap(
    WidgetTester tester, {
    ValueChanged<GeoPoint>? onTap,
    Brightness brightness = Brightness.light,
  }) async {
    await tester.pumpPage(
      AppMap(center: center, radiusInMeters: 1000, onTap: onTap),
      brightness: brightness,
      linkOpener: links,
    );
    await tester.pumpAndSettle();
  }

  group('AppMap', () {
    testWidgets('shows the whole radius around the center', (tester) async {
      await showMap(tester);

      final camera = MapCamera.of(tester.element(find.byType(TileLayer)));
      expect(camera.center.latitude, closeTo(41, 0.001));
      expect(camera.center.longitude, closeTo(29, 0.001));
      for (final edge in const [
        GeoPoint(41.0089, 29),
        GeoPoint(40.9911, 29),
        GeoPoint(41, 29.0118),
        GeoPoint(41, 28.9882),
      ]) {
        expect(camera.visibleBounds.contains(edge.latLng), isTrue);
      }
    });

    testWidgets('credits OpenStreetMap and links to its licence', (
      tester,
    ) async {
      when(() => links.open(MapTiles.copyrightPage))
          .thenAnswer((_) async => true);
      await showMap(tester);

      await tester.tap(find.text('© OpenStreetMap contributors'));

      verify(
        () => links.open(Uri.parse('https://www.openstreetmap.org/copyright')),
      ).called(1);
    });

    testWidgets('keeps the credit above the navigation bar', (tester) async {
      tester.view.padding = FakeViewPadding(
        bottom: 48 * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.reset);
      await showMap(tester);

      final map = tester.getRect(find.byType(AppMap));
      final credit = tester.getRect(find.textContaining('OpenStreetMap'));
      expect(credit.bottom, lessThanOrEqualTo(map.bottom - 48));
    });

    testWidgets('reports where it was tapped', (tester) async {
      final taps = <GeoPoint>[];
      await showMap(tester, onTap: taps.add);

      await tester.tapAt(tester.getCenter(find.byType(AppMap)));
      // The map waits to see whether this becomes a double tap.
      await tester.pump(const Duration(milliseconds: 500));

      expect(taps.single.metersTo(center), lessThan(20));
    });

    testWidgets('does not leave Istanbul', (tester) async {
      await showMap(tester);
      final map = find.byType(AppMap);
      final camera = MapCamera.of(tester.element(find.byType(TileLayer)));
      final controller = MapController.of(
        tester.element(find.byType(TileLayer)),
      )..move(const LatLng(39.93, 32.85), camera.minZoom!);
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.drag(map, const Offset(-300, -300));
        await tester.pumpAndSettle();
      }

      final center = controller.camera.center;
      expect(
        Istanbul.contains(GeoPoint(center.latitude, center.longitude)),
        isTrue,
      );
      final bounds = tester
          .widget<TileLayer>(find.byType(TileLayer))
          .tileBounds;
      expect(bounds?.contains(const LatLng(39.93, 32.85)), isFalse);
      expect(bounds?.contains(center), isTrue);
    });

    testWidgets('darkens the map in the dark theme', (tester) async {
      await showMap(tester, brightness: Brightness.dark);

      final tiles = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(tiles.tileBuilder, darkModeTileBuilder);
    });
  });

  test('real tiles come with our own User-Agent', () {
    // The real cache needs a folder on the phone, which tests do not have.
    const tiles = MapTiles(cache: DisabledMapCachingProvider());
    final provider = tiles.createProvider();
    addTearDown(provider.dispose);

    expect(
      provider.headers['User-Agent'],
      'UcuzPark (io.github.ztrahmet.ucuzpark)',
    );
  });
}
