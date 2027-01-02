import 'package:ucuzpark/data/http/json_reader.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

/// The Park and Ride service numbers its car parks differently from the normal
/// one. This keeps both apart in the app.
abstract final class ParkAndRideId {
  static const _offset = 1000000;

  static int toApp(int id) => id + _offset;

  static int toService(int id) => id - _offset;

  static bool isOne(int id) => id > _offset;
}

/// Parses the car parks for Park and Ride. Most of them are also in the normal
/// list, with the same name.
List<ListedCarPark> parseParkAndRide(Object? json) {
  if (json case {'result': {'areas': final List<dynamic> areas}}) {
    return areas
        .whereType<Map<String, dynamic>>()
        .map(_tryParseArea)
        .nonNulls
        .toList();
  }
  throw const FormatException('Expected a list of areas');
}

ListedCarPark? _tryParseArea(Map<String, dynamic> json) {
  try {
    final carPark = CarPark(
      id: ParkAndRideId.toApp(json.readInt('id')),
      name: json.readString('name'),
      location: GeoPoint(
        json.readDecimalText('latitude'),
        json.readDecimalText('longitude'),
      ),
      type: json.readString('location_type') == 'Açık Otopark'
          ? CarParkType.openAir
          : CarParkType.covered,
      capacity: json.readInt('total_capacity'),
      workHours: _workHours(json),
    );
    return (carPark: carPark, freeSpaces: json.readInt('available_capacity'));
  } on FormatException {
    return null;
  }
}

/// Writes the hours like the normal service. A day that ends at 23:59 or 00:00
/// has no end.
String _workHours(Map<String, dynamic> json) {
  final (start, end) = (
    json.readString('starts_at'),
    json.readString('ends_at'),
  );
  return start == '00:00' && (end == '23:59' || end == '00:00')
      ? '24 Saat'
      : '$start-$end';
}

/// Parses the detail of one car park, or returns null if it does not exist. The
/// free spaces are those of [now], because the service does not date them.
DetailAnswer? parseParkAndRideDetail(Object? json, {required DateTime now}) {
  if (json case {'result': {'objects': final List<dynamic> objects}}) {
    final record = objects.whereType<Map<String, dynamic>>().firstOrNull;
    if (record == null) return null;

    final monthly = record.readInt('base_price');
    return (
      detail: CarParkDetail(
        address: record.readOptionalString('address'),
        tariff: _writeTariff(record['tariffs']),
        freeMinutes: record.readInt('unpaid_duration'),
        isMeasured: true,
        monthlyLira: monthly > 0 ? monthly : null,
      ),
      freeSpaces: FreeSpaces(
        record.readInt('available_capacity'),
        measuredAt: now,
      ),
    );
  }
  throw const FormatException('Expected a list of objects');
}

/// Writes the prices for cars like the normal service does, for example
/// "0-1 Saat : 140,00;Tam Gün : 450,00". Other vehicles are left out.
String _writeTariff(Object? json) {
  final steps = [
    for (final entry in json is List ? json : const <Object?>[])
      if (entry
          case {
            'vehicle_type_id': {'name': 'Otomobil'},
            'time': final num minutes,
            'rate': final num lira,
          }
          when lira > 0)
        (minutes: minutes.toInt(), lira: lira),
  ]..sort((a, b) => a.minutes.compareTo(b.minutes));

  var from = 0;
  final entries = <String>[];
  for (final (:minutes, :lira) in steps) {
    final price = lira.toStringAsFixed(2).replaceAll('.', ',');
    entries.add('${_label(from, minutes)} : $price');
    from = minutes;
  }
  return entries.join(';');
}

String _label(int from, int to) {
  if (to == Duration.minutesPerDay) return 'Tam Gün';
  final areHours =
      from % Duration.minutesPerHour == 0 && to % Duration.minutesPerHour == 0;
  if (!areHours) return '$from-$to Dk';

  const hour = Duration.minutesPerHour;
  return '${from ~/ hour}-${to ~/ hour} Saat';
}
