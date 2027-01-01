import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

void main() {
  /// Checks the price in lira for each stay in minutes.
  void expectPrices(
    String tariff, {
    required int freeMinutes,
    required Map<int, int?> liraByMinutes,
  }) {
    final parsed = parseTariff(tariff);
    final prices = {
      for (final minutes in liraByMinutes.keys)
        minutes: switch (parsed.priceFor(
          Duration(minutes: minutes),
          freeMinutes: freeMinutes,
        )) {
          final price? => price.kurus / 100,
          null => null,
        },
    };

    expect(prices, liraByMinutes);
  }

  group('Tariff.priceFor', () {
    test('uses the total price of the range that contains the stay', () {
      expectPrices(
        [
          '0-1 Saat : 110,00;1-2 Saat : 140,00;2-4 Saat : 170,00',
          '4-8 Saat : 220,00;8-12 Saat : 260,00;Tam Gün : 370,00',
        ].join(';'),
        freeMinutes: 15,
        liraByMinutes: {
          15: 0,
          16: 110,
          60: 110,
          61: 140,
          3 * 60: 170,
          10 * 60: 260,
          12 * 60: 260,
          13 * 60: 370,
          24 * 60: 370,
        },
      );
    });

    test('uses the full day price after the last range', () {
      expectPrices(
        [
          '0-1 Saat : 120,00;1-2 Saat : 160,00;2-4 Saat : 220,00',
          '4-8 Saat : 270,00;Tam Gün : 320,00',
        ].join(';'),
        freeMinutes: 15,
        liraByMinutes: {8 * 60: 270, 10 * 60: 320},
      );
    });

    test('uses a full day price that stands alone for any stay', () {
      expectPrices(
        'Tam Gün : 370,00',
        freeMinutes: 0,
        liraByMinutes: {1: 370, 30: 370, 24 * 60: 370},
      );
    });

    test('continues where the free time ends', () {
      expectPrices(
        '25 Dk-1 Saat : 70,00;1-2 Saat : 80,00',
        freeMinutes: 25,
        liraByMinutes: {25: 0, 26: 70, 60: 70, 61: 80},
      );
      expectPrices(
        '1-2 Saat : 140,00;Tam Gün : 400,00',
        freeMinutes: 60,
        liraByMinutes: {60: 0, 61: 140},
      );
    });

    test('says up to which stay the price is the same', () {
      final tariff = parseTariff(
        '0-1 Saat : 90,00;1-2 Saat : 90,00;2-4 Saat : 120,00;Tam Gün : 200,00',
      );
      int? maxMinutes(int minutes) => tariff
          .priceFor(Duration(minutes: minutes), freeMinutes: 15)
          ?.maxMinutes;

      expect(maxMinutes(15), 15);
      expect(maxMinutes(16), 2 * 60);
      expect(maxMinutes(3 * 60), 4 * 60);
      expect(maxMinutes(5 * 60), 24 * 60);
    });

    test('is unknown when only other vehicles have prices', () {
      expectPrices(
        '1-2 Saat Otobüs : 10,00;2-3 Saat Otobüs : 20,00',
        freeMinutes: 60,
        liraByMinutes: {30: null, 90: null},
      );
    });

    test('is unknown after the last range without a full day price', () {
      expectPrices(
        '0-1 Saat : 110,00;1-2 Saat : 140,00',
        freeMinutes: 0,
        liraByMinutes: {120: 140, 121: null},
      );
    });
  });
}
