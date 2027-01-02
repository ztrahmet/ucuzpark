import 'package:ucuzpark/domain/tariff/tariff.dart';

/// Reads the car prices from a text such as
/// "0-1 Saat : 110,00;1-2 Saat : 140,00;Tam Gün : 370,00".
///
/// Entries for other vehicles, for events, and entries that cannot be read are
/// left out.
Tariff parseTariff(String text) => _parsed[text] ??= _parse(text);

/// There are only about 30 different tariffs for all car parks.
final _parsed = <String, Tariff>{};

Tariff _parse(String text) {
  final steps = <PriceStep>[];

  for (final entry in splitTariff(text)) {
    final label = _label.firstMatch(entry.label);
    final kurus = _parseKurus(entry.price);
    if (label == null || kurus == null) continue;

    steps.add(PriceStep(maxMinutes: _maxMinutes(label), kurus: kurus));
  }

  steps.sort((a, b) => a.maxMinutes.compareTo(b.maxMinutes));
  return Tariff(steps);
}

/// The end of the range, which is 24 hours for "Tam Gün".
int _maxMinutes(RegExpMatch label) {
  final end = label.namedGroup('end');
  if (end == null) return Duration.minutesPerDay;

  final isHours = label.namedGroup('unit')!.toLowerCase() == 'saat';
  return int.parse(end) * (isHours ? Duration.minutesPerHour : 1);
}

/// Splits a tariff into its labels and prices without changing them, for all
/// vehicles.
List<({String label, String price})> splitTariff(String text) {
  return [
    for (final entry in text.split(';'))
      if (entry.lastIndexOf(':') case final colon when colon >= 0)
        (
          label: entry.substring(0, colon).trim(),
          price: entry.substring(colon + 1).trim(),
        ),
  ];
}

/// Matches "0-1 Saat", "25 Dk-1 Saat" and "Tam Gün", alone or followed by
/// "Otomobil". Any other ending is a vehicle that is not a car.
///
/// The number of digits is limited here and in [_price], because larger numbers
/// are mistakes and do not fit into an int.
final _label = RegExp(
  r'^(?:\d+(?: (?:dk|saat))?\s*-\s*(?<end>\d{1,4}) (?<unit>dk|saat)|tam gün)'
  r'(?: otomobil)?$',
  caseSensitive: false,
  unicode: true,
);

/// Matches "110,00" and "1.250,00".
final _price = RegExp(r'^(\d{1,3}(?:\.\d{3}){1,2}|\d{1,9}),(\d{2})$');

int? _parseKurus(String text) {
  final match = _price.firstMatch(text);
  if (match == null) return null;

  final lira = int.parse(match[1]!.replaceAll('.', ''));
  final kurus = lira * 100 + int.parse(match[2]!);
  // Free parking is given as free minutes, so a price of 0 is missing data.
  return kurus == 0 ? null : kurus;
}
