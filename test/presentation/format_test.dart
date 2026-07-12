import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';

void main() {
  final english = lookupAppLocalizations(const Locale('en'));
  final turkish = lookupAppLocalizations(const Locale('tr'));

  test('formats durations', () {
    final examples = {
      const Duration(minutes: 30): ('30 min', '30 dk'),
      const Duration(hours: 1): ('1 hour', '1 saat'),
      const Duration(minutes: 90): ('1 h 30 min', '1 sa 30 dk'),
      const Duration(hours: 24): ('24 hours', '24 saat'),
    };
    for (final MapEntry(key: duration, value: (en, tr)) in examples.entries) {
      expect(english.duration(duration), en);
      expect(turkish.duration(duration), tr);
    }
  });

  test('formats distances', () {
    const examples = {
      4: ('0 m', '0 m'),
      346: ('350 m', '350 m'),
      994: ('990 m', '990 m'),
      996: ('1 km', '1 km'),
      1249: ('1.2 km', '1,2 km'),
      2000: ('2 km', '2 km'),
    };
    for (final MapEntry(key: meters, value: (en, tr)) in examples.entries) {
      expect(english.distance(meters), en);
      expect(turkish.distance(meters), tr);
    }
  });

  test('formats prices', () {
    const examples = {
      0: ('Free', 'Ücretsiz'),
      17000: ('₺170', '₺170'),
      9950: ('₺99.50', '₺99,50'),
      125000: ('₺1,250', '₺1.250'),
    };
    for (final MapEntry(key: kurus, value: (en, tr)) in examples.entries) {
      expect(english.price(kurus), en);
      expect(turkish.price(kurus), tr);
    }
  });

  test('every stay has its own text', () {
    final texts = ParkingSearch.stays.map(english.duration).toSet();

    expect(texts, hasLength(ParkingSearch.stays.length));
  });
}
