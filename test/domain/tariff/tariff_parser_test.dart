import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_detail_parser.dart';
import 'package:ucuzpark/domain/tariff/tariff.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

import '../../helpers/fixtures.dart';

void main() {
  Tariff realTariff(int id) {
    final answer = parseCarParkDetail(readFixture('ispark/detail_$id'));
    return parseTariff(answer!.detail.tariff);
  }

  /// Builds a tariff from hours and lira, which are easier to read.
  Tariff tariff(Map<int, int> liraByMaxHours, {int? fullDay}) {
    return Tariff([
      for (final MapEntry(key: hours, value: lira) in liraByMaxHours.entries)
        PriceStep(maxMinutes: hours * 60, kurus: lira * 100),
      if (fullDay != null) PriceStep(maxMinutes: 24 * 60, kurus: fullDay * 100),
    ]);
  }

  group('parseTariff reads the real tariff', () {
    test('with all ranges', () {
      expect(
        realTariff(3068),
        tariff({1: 110, 2: 140, 4: 170, 8: 220, 12: 260}, fullDay: 370),
      );
    });

    test('without an 8-12 hour range', () {
      expect(
        realTariff(315),
        tariff({1: 120, 2: 160, 4: 220, 8: 270}, fullDay: 320),
      );
    });

    test('that starts at 1 hour', () {
      expect(
        realTariff(2147),
        tariff({2: 140, 4: 180, 8: 220, 12: 280}, fullDay: 400),
      );
    });

    test('that starts with a 2 hour range', () {
      expect(
        realTariff(2430),
        tariff({2: 160, 4: 200, 8: 240, 12: 280}, fullDay: 400),
      );
    });

    test('that starts in minutes and has a price for every hour', () {
      expect(
        realTariff(1913),
        tariff({for (var hour = 1; hour <= 24; hour++) hour: 60 + hour * 10}),
      );
    });

    test('that only has a full day price', () {
      expect(realTariff(1133), tariff({}, fullDay: 370));
    });

    test('that has a price per vehicle', () {
      expect(
        realTariff(2449),
        tariff({3: 70, 5: 90, 8: 120, 12: 140}, fullDay: 220),
      );
    });

    test('that has an event price', () {
      expect(
        realTariff(1303),
        tariff({1: 110, 2: 140, 4: 170, 8: 220, 12: 260}, fullDay: 370),
      );
    });

    for (final (id, vehicles) in [(1912, 'buses'), (2216, 'trucks and vans')]) {
      test('that is only for $vehicles', () {
        expect(realTariff(id).steps, isEmpty);
      });
    }
  });

  group('parseTariff', () {
    test('sorts the ranges', () {
      expect(
        parseTariff('2-4 Saat : 170,00;0-1 Saat : 110,00'),
        tariff({1: 110, 4: 170}),
      );
    });

    test('reads ranges that end in minutes', () {
      expect(parseTariff('0-30 Dk : 50,00').steps, [
        const PriceStep(maxMinutes: 30, kurus: 5000),
      ]);
    });

    test('reads kuruş and thousands', () {
      expect(parseTariff('Tam Gün : 99,95').steps.single.kurus, 9995);
      expect(parseTariff('Tam Gün : 1.250,50').steps.single.kurus, 125050);
      expect(parseTariff('Tam Gün : 1250,00').steps.single.kurus, 125000);
    });

    test('ignores spacing, letter case and empty entries', () {
      expect(
        parseTariff(' 0-1 SAAT:110,00 ;; TAM GÜN :370,00; '),
        tariff({1: 110}, fullDay: 370),
      );
    });

    test('keeps the readable entries of a partly broken tariff', () {
      expect(
        parseTariff('0-1 Saat;1-2 Saat : ücretsiz;2-4 Saat : 170,00'),
        tariff({4: 170}),
      );
    });

    test('leaves out numbers that are too large to be real', () {
      const large = '99999999999999999999';

      expect(
        parseTariff(
          [
            '0-$large Saat : 10,00;1-2 Saat : $large,00',
            '2-4 Saat : 1.000.000.000.000.000.000,00;4-8 Saat : 170,00',
          ].join(';'),
        ),
        tariff({8: 170}),
      );
    });

    for (final text in ['', 'Ücretsiz', 'Tam Gün : ', 'Tam Gün : 0,00']) {
      test('finds no price in "$text"', () {
        expect(parseTariff(text).steps, isEmpty);
      });
    }

    for (final vehicle in [
      ...['Kamyon', 'Tır', 'Otobüs', 'Minibüs-Kamyonet', 'Motosiklet'],
    ]) {
      test('leaves out prices for $vehicle', () {
        expect(
          parseTariff('0-1 Saat $vehicle : 10,00;Tam Gün $vehicle : 20,00'),
          tariff({}),
        );
      });
    }
  });
}
