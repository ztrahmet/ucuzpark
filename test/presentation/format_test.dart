import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';

import '../helpers/car_parks.dart';

void main() {
  final english = lookupAppLocalizations(const Locale('en'));
  final turkish = lookupAppLocalizations(const Locale('tr'));

  test('formats durations', () {
    final examples = {
      const Duration(minutes: 30): ('30 min', '30 dk'),
      const Duration(hours: 1): ('1 h', '1 sa'),
      const Duration(minutes: 90): ('1 h 30 min', '1 sa 30 dk'),
      const Duration(hours: 24): ('24 h', '24 sa'),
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
      expect(english.distance(meters), en.replaceAll(' ', '\u00a0'));
      expect(turkish.distance(meters), tr.replaceAll(' ', '\u00a0'));
    }
  });

  test('formats prices', () {
    const examples = {
      0: ('Free', 'Ücretsiz'),
      17000: ('₺170', '₺170'),
      9950: ('₺99.50', '₺99,50'),
      125000: ('₺1,250', '₺1.250'),
      null: ('–', '–'),
    };
    for (final MapEntry(key: kurus, value: (en, tr)) in examples.entries) {
      expect(english.price(kurus), en);
      expect(turkish.price(kurus), tr);
    }
  });

  test('formats times in Istanbul', () {
    expect(english.clock(DateTime.utc(2026, 6, 15, 20, 59)), '23:59');
    expect(english.clock(DateTime.utc(2026, 6, 15, 21, 5)), '00:05');
    expect(english.timeOfDay(const Duration(hours: 8)), '08:00');
  });

  test('formats how long ago something was', () {
    expect(english.age(const Duration(seconds: 59)), 'just now');
    expect(english.age(const Duration(minutes: 59)), '59 min ago');
    expect(english.age(const Duration(hours: 2, minutes: 50)), '2 h ago');
    expect(turkish.age(const Duration(minutes: 5)), '5 dk önce');
  });

  test('formats opening hours', () {
    String? hours(String text, {CarParkType type = CarParkType.covered}) {
      return english.hoursOf(testCarPark(workHours: text, type: type));
    }

    expect(hours('24 Saat'), 'Open 24 hours');
    expect(hours('08:00-00:00'), 'Open 08:00–00:00');
    expect(
      hours('08:00-18:00', type: CarParkType.onStreet),
      'Staffed 08:00–18:00',
    );
    expect(hours('Hafta içi'), 'Hafta içi');
    expect(hours(''), isNull);
  });

  test('explains a missing price', () {
    String? reason(ParkingOption option) => english.noPriceReason(option);

    expect(reason(testOption()), isNull);
    expect(reason(testOption(kurus: null)), 'Price unknown');
    expect(
      reason(testOption(kurus: null, hasDetail: false)),
      'Price not loaded',
    );
    expect(
      reason(
        testOption(
          kurus: null,
          type: CarParkType.onStreet,
          openingStatus: OpeningStatus.closed,
        ),
      ),
      'No price at this hour',
    );
  });
}
