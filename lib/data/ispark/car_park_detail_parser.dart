import 'package:ucuzpark/data/json_reader.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

/// Parses the detail of one car park.
///
/// Returns null if the car park does not exist: the API answers unknown ids
/// with an empty record whose id is 0. Throws a [FormatException] if the
/// response cannot be read.
DetailAnswer? parseCarParkDetail(Object? json) {
  if (json is! List) throw const FormatException('Expected a list');
  if (json.isEmpty) return null;

  final record = json.first;
  if (record is! Map<String, dynamic>) {
    throw const FormatException('Expected an object');
  }

  if (record.readInt('parkID') == 0) return null;

  final measuredAt = _parseIstanbulTime(
    record.readOptionalString('updateDate'),
  );
  return (
    detail: CarParkDetail(
      address: record.readOptionalString('address'),
      tariff: record.readOptionalString('tariff'),
      isMeasured: measuredAt != null,
    ),
    // Without a time the API sends 0, although nothing was measured.
    freeSpaces: measuredAt == null
        ? null
        : FreeSpaces(record.readInt('emptyCapacity'), measuredAt: measuredAt),
  );
}

final _istanbulTime = RegExp(
  r'^(\d{2})\.(\d{2})\.(\d{4}) (\d{2}):(\d{2}):(\d{2})$',
);

/// Parses a time in the format "dd.MM.yyyy HH:mm:ss". Returns null if it is
/// missing or has another format.
DateTime? _parseIstanbulTime(String text) {
  final match = _istanbulTime.firstMatch(text);
  if (match == null) return null;

  final [day, month, year, hour, minute, second] = [
    for (var group = 1; group <= 6; group++) int.parse(match[group]!),
  ];
  return istanbulTimeToUtc(year, month, day, hour, minute, second);
}
