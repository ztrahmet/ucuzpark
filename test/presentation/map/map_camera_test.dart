import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_native_ffi/maplibre_native_ffi.dart' as engine;
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/map/map_camera.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';

import '../../helpers/map_engine.dart';

void main() {
  const upright = Size(390, 844);
  const point = GeoPoint(41.03, 28.98);

  MapCamera cameraFor(
    MapArea area, {
    Size size = upright,
    EdgeInsets covered = EdgeInsets.zero,
  }) => MapCamera.showing(area, size: size, covered: covered);

  test('MapCamera shows an area like the engine of the map would', () async {
    final map = await startMapEngine();
    for (final (size, covered) in const [
      (upright, EdgeInsets.only(top: 90, bottom: 470)),
      (upright, EdgeInsets.only(top: 90, bottom: 150)),
      (Size(844, 390), EdgeInsets.only(top: 64, left: 440)),
    ]) {
      // For the engine, the visible part is the whole map.
      final visible = covered.deflateSize(size);
      await map.resize(
        engine.LogicalExtent(
          width: visible.width.round(),
          height: visible.height.round(),
          scaleFactor: 1,
        ),
      );
      for (final area in [
        MapArea.around(point, radiusInMeters: 500),
        MapArea.around(const GeoPoint(41.55, 28.1), radiusInMeters: 3000),
        // Wider than tall, and the other way round.
        MapArea([point, point.moved(east: 4000)]),
        MapArea([point, point.moved(north: -4000, east: 300)]),
        MapArea.exactly(point, point.moved(north: -900, east: 700)),
      ]) {
        final expected = await map.cameraForArea(
          engine.CameraFitArea.coordinates(
            engine.CameraFitCoordinates(
              coordinates: [
                for (final GeoPoint(:latitude, :longitude) in area.points)
                  engine.LatLng(latitude: latitude, longitude: longitude),
              ],
            ),
          ),
          fitOptions: engine.CameraFitOptions(margin: _insets(area.margin)),
        );
        final camera = cameraFor(area, size: size, covered: covered);
        final reason = '$size $covered $area';
        expect(camera.zoom, closeTo(expected.zoom!, 0.001), reason: reason);
      }
    }
  });

  test('MapCamera is not closer than useful, or than the map can be', () {
    expect(cameraFor(const MapArea([point])).zoom, 16.5);
    expect(cameraFor(MapArea.exactly(point, point)).zoom, MapCamera.maxZoom);
    expect(
      cameraFor(MapArea.around(point, radiusInMeters: 900000)).zoom,
      MapCamera.minZoom,
    );
  });

  test('MapCamera has the middle of the area in the center', () {
    final center = cameraFor(MapArea.around(point, radiusInMeters: 800)).center;
    expect(center.metersTo(point), lessThan(1));
  });
}

engine.EdgeInsets _insets(EdgeInsets insets) => engine.EdgeInsets(
  top: insets.top,
  left: insets.left,
  bottom: insets.bottom,
  right: insets.right,
);
