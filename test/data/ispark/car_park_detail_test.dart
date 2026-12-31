import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_detail_parser.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';

import '../../helpers/fixtures.dart';

void main() {
  List<Object?> response([Map<String, dynamic> changes = const {}]) {
    return [
      {
        'parkID': 7,
        'emptyCapacity': 40,
        'updateDate': '15.06.2026 01:30:00',
        'tariff': 'Tam Gün : 370,00',
        'address': 'Test Sokak 1',
        ...changes,
      },
    ];
  }

  group('parseCarParkDetail', () {
    test('reads a real detail', () {
      expect(
        parseCarParkDetail(readFixture('ispark/detail_2449')),
        isA<CarParkDetail>()
            .having((detail) => detail.carParkId, 'carParkId', 2449)
            .having((detail) => detail.address, 'address', isNotEmpty)
            .having(
              (detail) => detail.tariff,
              'tariff',
              startsWith('0-3 Saat Kamyon : 120,00;'),
            )
            .having(
              (detail) => detail.freeSpaces,
              'freeSpaces',
              FreeSpaces(
                1500,
                measuredAt: DateTime.utc(2026, 6, 13, 3, 17, 59),
              ),
            ),
      );
    });

    for (final id in [
      ...[3068, 2147, 1913, 1912, 2216],
      ...[2449, 1303, 2430, 1133, 315],
    ]) {
      test('reads the real detail of car park $id', () {
        final detail = parseCarParkDetail(readFixture('ispark/detail_$id'));

        expect(detail?.carParkId, id);
        expect(detail?.tariff, isNotEmpty);
      });
    }

    test('returns null for the record of an unknown id', () {
      expect(
        parseCarParkDetail(readFixture('ispark/detail_unknown_id')),
        isNull,
      );
      expect(parseCarParkDetail(<Object?>[]), isNull);
    });

    test('converts Istanbul time to UTC, also across midnight', () {
      expect(
        parseCarParkDetail(response())?.freeSpaces?.measuredAt,
        DateTime.utc(2026, 6, 14, 22, 30),
      );
    });

    test('keeps 0 free spaces when they were measured', () {
      final detail = parseCarParkDetail(response({'emptyCapacity': 0}));

      expect(detail?.freeSpaces?.count, 0);
    });

    for (final time in [null, '', '2026-06-15 01:30', '15.06.2026']) {
      test('does not know the free spaces when the time is "$time"', () {
        final detail = parseCarParkDetail(
          response({'updateDate': time, 'emptyCapacity': 0}),
        );

        expect(detail, isNotNull);
        expect(detail?.freeSpaces, isNull);
      });
    }

    test('accepts a missing tariff and address', () {
      final detail = parseCarParkDetail(
        response({'tariff': null, 'address': null}),
      );

      expect(detail?.tariff, isEmpty);
      expect(detail?.address, isEmpty);
    });

    test('fails when the response cannot be read', () {
      for (final broken in <Object?>[
        null,
        '<html>Bakım</html>',
        [null],
        response({'parkID': 'seven'}),
      ]) {
        expect(() => parseCarParkDetail(broken), throwsFormatException);
      }
    });
  });
}
