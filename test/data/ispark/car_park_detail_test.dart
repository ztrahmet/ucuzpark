import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_detail_parser.dart';
import 'package:ucuzpark/domain/istanbul.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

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
        'freeTime': 15,
        'monthlyFee': 0.0,
        ...changes,
      },
    ];
  }

  group('parseCarParkDetail', () {
    test('reads a real detail', () {
      final answer = parseCarParkDetail(readFixture('ispark/detail_2449'))!;

      expect(answer.detail.address, isNotEmpty);
      expect(answer.detail.tariff, startsWith('0-3 Saat Kamyon : 120,00;'));
      expect(answer.detail.isMeasured, isTrue);
      expect(
        answer.freeSpaces,
        FreeSpaces(1500, measuredAt: DateTime.utc(2026, 6, 13, 3, 17, 59)),
      );
    });

    test('reads free minutes, the monthly price and the outline', () {
      final detail = parseCarParkDetail(readFixture('ispark/detail_3068'))!
          .detail;

      expect(detail.freeMinutes, 15);
      expect(detail.monthlyLira, greaterThan(0));
      expect(detail.outline, hasLength(greaterThan(3)));
      expect(detail.outline.first, detail.outline.last);
      expect(Istanbul.contains(detail.outline.first), isTrue);
    });

    test('has no monthly price or outline when the source has none', () {
      final detail = parseCarParkDetail(response())!.detail;

      expect(detail.monthlyLira, isNull);
      expect(detail.outline, isEmpty);
    });

    test('reads the first of several areas', () {
      final detail = parseCarParkDetail(
        response({
          'areaPolygon':
              'MULTIPOLYGON (((29.1 41.1, 29.2 41.2)), ((28.1 41.1)))',
        }),
      )!.detail;

      expect(detail.outline, const [
        GeoPoint(41.1, 29.1),
        GeoPoint(41.2, 29.2),
      ]);
    });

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
      final answer = parseCarParkDetail(response({'emptyCapacity': 0}));

      expect(answer?.freeSpaces?.count, 0);
    });

    test('does not know the free spaces without a readable time', () {
      for (final time in [null, '', '2026-06-15 01:30', '15.06.2026']) {
        final answer = parseCarParkDetail(
          response({'updateDate': time, 'emptyCapacity': 0}),
        );
        expect(answer?.detail.isMeasured, isFalse, reason: time);
        expect(answer?.freeSpaces, isNull, reason: time);
      }
    });

    test('accepts a missing tariff and address', () {
      final answer = parseCarParkDetail(
        response({'tariff': null, 'address': null}),
      );

      expect(answer?.detail.tariff, isEmpty);
      expect(answer?.detail.address, isEmpty);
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
