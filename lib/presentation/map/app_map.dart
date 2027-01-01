import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/l10n/l10n.dart';

extension GeoPointOnMap on GeoPoint {
  LatLng get latLng => LatLng(latitude, longitude);
}

/// A map of Istanbul that first shows the area within [radiusInMeters] around
/// [center]. It cannot be moved away from the city.
class AppMap extends StatefulWidget {
  const AppMap({
    required this.center,
    required this.radiusInMeters,
    this.layers = const [],
    this.onTap,
    super.key,
  });

  final GeoPoint center;
  final int radiusInMeters;

  /// What to draw on the map, for example a [MarkerLayer].
  final List<Widget> layers;

  final ValueChanged<GeoPoint>? onTap;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  // Created once per map. The tile layer disposes it.
  late final TileProvider _tileProvider = context
      .read<MapTiles>()
      .createProvider();

  static final _istanbul = LatLngBounds(
    const LatLng(Istanbul.south, Istanbul.west),
    const LatLng(Istanbul.north, Istanbul.east),
  );

  LatLngBounds get _startArea {
    final center = widget.center.latLng;
    return LatLngBounds.fromPoints([
      for (final bearing in [0, 90, 180, 270])
        const Distance().offset(center, widget.radiusInMeters, bearing),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onTap = widget.onTap;

    return Semantics(
      label: context.l10n.mapLabel,
      child: FlutterMap(
        options: MapOptions(
          cameraConstraint: CameraConstraint.containCenter(bounds: _istanbul),
          initialCameraFit: CameraFit.bounds(
            bounds: _startArea,
            padding: const EdgeInsets.all(24),
          ),
          minZoom: 9,
          maxZoom: MapTiles.maxZoom,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
          onTap: onTap == null
              ? null
              : (_, point) => onTap(GeoPoint(point.latitude, point.longitude)),
        ),
        children: [
          TileLayer(
            urlTemplate: MapTiles.urlTemplate,
            tileProvider: _tileProvider,
            tileBounds: _istanbul,
            tileBuilder: isDark ? darkModeTileBuilder : null,
          ),
          ...widget.layers,
          const _Attribution(),
        ],
      ),
    );
  }
}

/// The credit that OpenStreetMap asks for. It must always be visible.
class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      // Keeps it above the navigation bar of the phone.
      child: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => unawaited(
            context.read<LinkOpener>().open(MapTiles.copyrightPage),
          ),
          // Small to look at, but large enough to tap.
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            child: Align(
              alignment: Alignment.bottomRight,
              widthFactor: 1,
              heightFactor: 1,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0.85),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    context.l10n.mapAttribution,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
