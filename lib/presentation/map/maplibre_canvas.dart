import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:maplibre/maplibre.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/design/app_motion.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/map/map_camera.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';
import 'package:ucuzpark/presentation/map/map_style.dart';

/// Draws the map with MapLibre, from the data of OpenFreeMap. What was seen
/// before stays on the phone for a while, so it also shows offline.
class MapLibreCanvas implements MapCanvas {
  new() {
    MapLibreNetwork.userAgent = 'UcuzPark (io.github.ztrahmet.ucuzpark)';
  }

  @override
  Widget build({
    required AppColors colors,
    required MapArea area,
    required EdgeInsets covered,
    required ValueChanged<Offset> onTap,
    required Widget Function(MapPositions positions) overlay,
  }) {
    return _MapLibreView(
      colors: colors,
      area: area,
      covered: covered,
      onTap: onTap,
      overlay: overlay,
    );
  }
}

class const _MapLibreView({
  required final AppColors colors,
  required final MapArea area,
  required final EdgeInsets covered,
  required final ValueChanged<Offset> onTap,
  required final Widget Function(MapPositions positions) overlay,
}) extends StatefulWidget {
  @override
  State<_MapLibreView> createState() => _MapLibreViewState();
}

class _MapLibreViewState extends State<_MapLibreView> {
  /// From the center of Istanbul to each side. The whole map stays within this
  /// square, also what is behind the sheet. So it is larger than Istanbul, to
  /// have room for every place of it in the middle of the visible part.
  static const double _reachInMeters = 200000;

  static final GeoBox _bounds = GeoBox(
    west: Istanbul.center.moved(east: -_reachInMeters).longitude,
    south: Istanbul.center.moved(north: -_reachInMeters).latitude,
    east: Istanbul.center.moved(east: _reachInMeters).longitude,
    north: Istanbul.center.moved(north: _reachInMeters).latitude,
  );

  MapController? _controller;

  @override
  void didUpdateWidget(_MapLibreView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.area != widget.area || oldWidget.covered != widget.covered) {
      // The map has to know the covered part before it moves.
      WidgetsBinding.instance.addPostFrameCallback((_) => _showArea());
    }
  }

  void _showArea({bool isAnimated = true}) {
    final controller = _controller;
    if (!mounted || controller == null) return;

    unawaited(
      !isAnimated || MediaQuery.disableAnimationsOf(context)
          ? controller.moveCamera(_camera)
          : controller.animateCamera(
              _camera,
              animation: const CameraAnimation.ease(duration: AppMotion.map),
            ),
    );
  }

  CameraUpdate get _camera {
    final camera = MapCamera.showing(
      widget.area,
      size: MediaQuery.sizeOf(context),
      covered: widget.covered,
    );
    return CameraUpdate.position(
      center: camera.center.geographic,
      zoom: camera.zoom,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MapLibreMap(
      options: MapOptions(
        style: MapStyle.json(mapStyle(widget.colors.brightness)),
        loadColor: widget.colors.map,
        initCamera: _camera,
        minZoom: MapCamera.minZoom,
        maxZoom: MapCamera.maxZoom,
        maxBounds: _bounds,
        padding: widget.covered + widget.area.margin,
        // The map only moves with the animation, not when the sheet does.
        paddingKeep: .picture,
        movements: const MapMovements(rotate: false, pitch: false),
      ),
      onMapCreated: (controller) {
        _controller = controller;
        // The covered part may have changed since the first frame.
        _showArea(isAnimated: false);
      },
      onClick: (event) => widget.onTap(event.screenPoint),
      children: [
        Builder(
          builder: (context) {
            final controller = MapController.maybeOf(context);
            // Builds this again with every movement.
            final camera = CameraPosition.maybeOf(context);
            if (controller == null || camera == null) {
              return const SizedBox.shrink();
            }
            return widget.overlay(_Positions(controller));
          },
        ),
      ],
    );
  }
}

class const _Positions(final MapController _controller)
    implements MapPositions {
  @override
  List<Offset> toScreen(List<GeoPoint> points) {
    return _controller.toScreenLocations([
      for (final point in points) point.geographic,
    ]);
  }

  @override
  GeoPoint toPoint(Offset position) {
    final Geographic(:lat, :lon) = _controller.toLngLat(position);
    return GeoPoint(lat, lon);
  }
}

extension on GeoPoint {
  Geographic get geographic => Geographic(lon: longitude, lat: latitude);
}
