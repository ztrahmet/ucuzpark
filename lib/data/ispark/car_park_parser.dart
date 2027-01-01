import 'package:ucuzpark/data/json_reader.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

/// Parses the list of all car parks and leaves out records that are broken or
/// repeated.
///
/// Throws a [FormatException] if the response is not a list, or if none of its
/// records can be read. An empty result would look like "no car parks nearby".
List<ListedCarPark> parseCarParks(Object? json) {
  if (json is! List) throw const FormatException('Expected a list');

  final carParks = {
    for (final listed in json.map(_tryParseCarPark).nonNulls)
      listed.carPark.id: listed,
  };
  if (carParks.isEmpty && json.isNotEmpty) {
    throw const FormatException('No readable car park in the list');
  }
  return carParks.values.toList();
}

ListedCarPark? _tryParseCarPark(Object? record) {
  if (record is! Map<String, dynamic>) return null;
  try {
    return _parseCarPark(record);
  } on FormatException {
    return null;
  }
}

ListedCarPark _parseCarPark(Map<String, dynamic> json) {
  final id = json.readInt('parkID');
  if (id <= 0) throw const FormatException('Not a real car park');

  final carPark = CarPark(
    id: id,
    name: json.readString('parkName'),
    location: GeoPoint(
      json.readDecimalText('lat'),
      json.readDecimalText('lng'),
    ),
    type: _parseType(json.readString('parkType')),
    capacity: json.readInt('capacity'),
    workHours: json.readString('workHours'),
    freeMinutes: json.readInt('freeTime'),
  );
  return (carPark: carPark, freeSpaces: json.readInt('emptyCapacity'));
}

CarParkType _parseType(String text) => switch (text) {
  'AÇIK OTOPARK' => CarParkType.openAir,
  'KAPALI OTOPARK' => CarParkType.covered,
  'YOL ÜSTÜ' => CarParkType.onStreet,
  _ => CarParkType.other,
};
