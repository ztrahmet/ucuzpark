import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/map/app_map.dart';

/// A pin whose tip points at the destination.
Marker destinationMarker(BuildContext context, GeoPoint location) {
  return Marker(
    point: location.latLng,
    width: 40,
    height: 40,
    alignment: Alignment.topCenter,
    child: Icon(
      Icons.location_pin,
      size: 40,
      color: Theme.of(context).colorScheme.error,
      semanticLabel: context.l10n.mapDestination,
    ),
  );
}
