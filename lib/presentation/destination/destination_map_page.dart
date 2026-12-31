import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/app/app_routes.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';
import 'package:ucuzpark/presentation/map/destination_marker.dart';

/// Lets the user tap a [Destination] for the search page on the map.
class DestinationMapPage extends StatefulWidget {
  const DestinationMapPage({super.key});

  @override
  State<DestinationMapPage> createState() => _DestinationMapPageState();
}

class _DestinationMapPageState extends State<DestinationMapPage> {
  static const _istanbul = GeoPoint(41.0258, 28.9984);

  GeoPoint? _chosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chosen = _chosen;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.destinationChooseOnMap)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.destinationMapHint),
            ),
          ),
          Expanded(
            child: AppMap(
              center: _istanbul,
              radiusInMeters: 7000,
              onTap: (point) => setState(() => _chosen = point),
              layers: [
                if (chosen != null)
                  MarkerLayer(markers: [destinationMarker(context, chosen)]),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: chosen == null
              ? null
              : () => context.go(AppRoutes.searchFor(MapPoint(chosen))),
          child: Text(l10n.destinationMapConfirm),
        ),
      ),
    );
  }
}
