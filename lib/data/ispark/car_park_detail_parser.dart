import 'package:ucuzpark/data/json_reader.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';

/// Parses the detail of one car park.
///
/// Returns null if the car park does not exist: the API answers unknown ids
/// with an empty record whose id is 0. Throws a [FormatException] if the
/// response cannot be read.
CarParkDetail? parseCarParkDetail(Object? json) {
  if (json is! List) throw const FormatException('Expected a list');
  if (json.isEmpty) return null;

  final record = json.first;
  if (record is! Map<String, dynamic>) {
    throw const FormatException('Expected an object');
  }

  final id = record.readInt('parkID');
  if (id == 0) return null;

  final measuredAt = _parseIstanbulTime(
    record.readOptionalString('updateDate'),
  );
  return CarParkDetail(
    carParkId: id,
    address: record.readOptionalString('address'),
    tariff: record.readOptionalString('tariff'),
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
