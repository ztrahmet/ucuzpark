import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';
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
    final radius = widget.search.radius.meters;
    final selected = widget.options
        .where((option) => option.carPark.id == _selectedId)
        .firstOrNull;

    return Column(
      children: [
        Expanded(
          child: AppMap(
            center: destination,
            radiusInMeters: radius,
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
                  Marker(
                    point: destination.latLng,
                    width: 40,
                    height: 40,
                    // The tip of the pin is at the bottom.
                    alignment: Alignment.topCenter,
                    child: Icon(
                      Icons.location_pin,
                      size: 40,
                      color: colors.error,
                      semanticLabel: context.l10n.mapDestination,
                    ),
                  ),
                  // Later markers are drawn on top, so the best one is last.
                  for (final option in widget.options.reversed)
                    if (option != selected) _markerFor(option),
                  if (selected != null) _markerFor(selected, isSelected: true),
                ],
              ),
            ],
          ),
        ),
        if (selected != null)
          SafeArea(
            top: false,
            minimum: const EdgeInsets.all(8),
            child: SizedBox(
              width: double.infinity,
              child: ParkingOptionCard(option: selected),
            ),
          ),
      ],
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
