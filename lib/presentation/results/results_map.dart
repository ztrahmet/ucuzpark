import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';
import 'package:ucuzpark/presentation/map/destination_marker.dart';
import 'package:ucuzpark/presentation/results/parking_option_card.dart';

/// The car parks as prices on a map. Tapping one shows its card.
class ResultsMap extends StatefulWidget {
  const ResultsMap({required this.search, required this.options, super.key});

  final ParkingSearch search;

  /// Best first.
  final List<ParkingOption> options;

  @override
  State<ResultsMap> createState() => _ResultsMapState();
}

class _ResultsMapState extends State<ResultsMap> {
  int? _selectedId;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final destination = widget.search.destination.location;
    final radius = widget.search.radiusInMeters;
    // The only result may be farther away than the user wanted.
    final nearest = widget.options.fold(
      double.infinity,
      (meters, option) => min(meters, option.meters),
    );
    final visibleRadius = nearest.isFinite
        ? max(radius, nearest.ceil())
        : radius;
    final selected = widget.options
        .where((option) => option.carPark.id == _selectedId)
        .firstOrNull;

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          Expanded(
            // The card below the map already keeps clear of the navigation bar.
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: selected != null,
              child: AppMap(
                // Shows the whole area again when it changes.
                key: ValueKey(visibleRadius),
                center: destination,
                radiusInMeters: visibleRadius,
                onTap: (_) => setState(() => _selectedId = null),
                layers: [
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: destination.latLng,
                        radius: radius.toDouble(),
                        useRadiusInMeter: true,
                        color: colors.primary.withValues(alpha: 0.08),
                        borderColor: colors.primary,
                        borderStrokeWidth: 1,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      destinationMarker(context, destination),
                      // Later markers are drawn on top, so the best is last.
                      for (final option in widget.options.reversed)
                        if (option != selected) _markerFor(option),
                      if (selected != null)
                        _markerFor(selected, isSelected: true),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (selected != null)
            // Leaves room for the map, also in landscape or with large text.
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight / 2),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.all(8),
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: double.infinity,
                    child: ParkingOptionCard(
                      option: selected,
                      search: widget.search,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Marker _markerFor(ParkingOption option, {bool isSelected = false}) {
    return Marker(
      key: ValueKey(option.carPark.id),
      point: option.carPark.location.latLng,
      width: 80,
      height: 48,
      child: _PriceMarker(
        option: option,
        isSelected: isSelected,
        onTap: () => setState(() => _selectedId = option.carPark.id),
      ),
    );
  }
}

class _PriceMarker extends StatelessWidget {
  const _PriceMarker({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final ParkingOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (option) {
      _ when isSelected => (colors.primary, colors.onPrimary),
      ParkingOption(isAvailable: false) => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      _ => (colors.primaryContainer, colors.onPrimaryContainer),
    };
    final price = switch (option.kurus) {
      final kurus? => l10n.price(kurus),
      null => l10n.mapPriceUnknown,
    };

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${option.carPark.name}, ${l10n.priceOf(option)}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Material(
            color: background,
            elevation: 2,
            shape: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: FittedBox(
                child: Text(
                  price,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.bold,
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
