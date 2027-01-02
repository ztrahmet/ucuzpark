import 'package:ucuzpark/data/http/json_reader.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Parses places in Istanbul from a Photon response (GeoJSON).
///
/// Leaves out broken records, other provinces, and places that would look the
/// same in a list. Throws a [FormatException] if the response has no list of
/// places.
List<Place> parsePlaces(Object? json) {
  if (json case {'features': final List<dynamic> features}) {
    final places = <(String, String), Place>{};
    for (final place in features.map(_tryParsePlace).nonNulls) {
      places.putIfAbsent((place.name, place.area), () => place);
    }
    return places.values.toList();
  }
  throw const FormatException('Expected a list of features');
}

Place? _tryParsePlace(Object? feature) {
  if (feature case {
    'properties': final Map<String, dynamic> properties,
    'geometry': {
      // GeoJSON puts the longitude first.
      'coordinates': [final num longitude, final num latitude, ...],
    },
  }) {
    try {
      if (properties.readOptionalString('state') != 'İstanbul') return null;

      final street = [
        properties.readOptionalString('street'),
        properties.readOptionalString('housenumber'),
      ].where((part) => part.isNotEmpty).join(' ');
      // Plain addresses have no name.
      final ownName = properties.readOptionalString('name');
      final name = ownName.isEmpty ? street : ownName;
      if (name.isEmpty) return null;

      final area = {
        street,
        properties.readOptionalString('district'),
        properties.readOptionalString('city'),
      }.where((part) => part.isNotEmpty && part != name).join(', ');

      return Place(
        name: name,
        area: area,
        location: GeoPoint(latitude.toDouble(), longitude.toDouble()),
      );
    } on FormatException {
      return null;
    }
  }
  return null;
}
