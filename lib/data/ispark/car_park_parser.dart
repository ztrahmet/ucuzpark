import 'package:ucuzpark/data/json_reader.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

/// Parses the list of all car parks and leaves out records that are broken or
/// repeated.
///
/// Throws a [FormatException] if the response is not a list, or if none of its
/// records can be read. An empty result would look like "no car parks nearby".
List<CarPark> parseCarParks(Object? json) {
  if (json is! List) throw const FormatException('Expected a list');

  final carParks = {
    for (final carPark in json.map(_tryParseCarPark).nonNulls)
      carPark.id: carPark,
  };
  if (carParks.isEmpty && json.isNotEmpty) {
    throw const FormatException('No readable car park in the list');
  }
  return carParks.values.toList();
}

CarPark? _tryParseCarPark(Object? record) {
  if (record is! Map<String, dynamic>) return null;
  try {
    return _parseCarPark(record);
  } on FormatException {
    return null;
  }
}

CarPark _parseCarPark(Map<String, dynamic> json) {
  final id = json.readInt('parkID');
  if (id <= 0) throw const FormatException('Not a real car park');

  return CarPark(
    id: id,
    name: json.readString('parkName'),
    district: json.readString('district'),
    location: GeoPoint(
      json.readDecimalText('lat'),
      json.readDecimalText('lng'),
    ),
    type: _parseType(json.readString('parkType')),
    capacity: json.readInt('capacity'),
    listedFreeSpaces: json.readInt('emptyCapacity'),
    workHours: json.readString('workHours'),
    freeMinutes: json.readInt('freeTime'),
  );
}

CarParkType _parseType(String text) => switch (text) {
  'AÇIK OTOPARK' => CarParkType.openAir,
  'KAPALI OTOPARK' => CarParkType.covered,
  'YOL ÜSTÜ' => CarParkType.onStreet,
  _ => CarParkType.other,
};
