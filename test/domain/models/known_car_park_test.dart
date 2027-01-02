import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

import '../../helpers/car_parks.dart';

void main() {
  final carPark = testCarPark();
  final later = testTime.add(const Duration(minutes: 5));
  final unknown = KnownCarPark(carPark: carPark, listedAt: testTime);

  KnownCarPark listed(KnownCarPark known, int freeSpaces) {
    final data = (carPark: carPark, freeSpaces: freeSpaces);
    return known.withListed((data: data, loadedAt: later));
  }

  KnownCarPark detailed(KnownCarPark known, int? freeSpaces) {
    final data = testDetail(freeSpaces: freeSpaces);
    return known.withDetail((data: data, loadedAt: testTime));
  }

  group('KnownCarPark free spaces', () {
    test('are those that were loaded last', () {
      expect(
        detailed(listed(unknown, 40), 12).freeSpaces,
        FreeSpaces(12, measuredAt: testTime),
      );
      expect(
        listed(detailed(unknown, 12), 40).freeSpaces,
        FreeSpaces(40, measuredAt: later),
      );
      expect(listed(unknown, 0).freeSpaces?.count, 0);
    });

    test('are only 1 if the source counts them here', () {
      expect(listed(detailed(unknown, 12), 1).freeSpaces?.count, 1);
      // Otherwise, a 1 means "no data".
      expect(listed(unknown, 1).freeSpaces, isNull);
      expect(listed(detailed(unknown, null), 1).freeSpaces, isNull);
    });
  });

  group('KnownCarPark stopped counting', () {
    KnownCarPark measured(Duration age) => unknown.withDetail((
      data: (
        detail: testDetail().detail,
        freeSpaces: FreeSpaces(12, measuredAt: testTime.subtract(age)),
      ),
      loadedAt: testTime,
    ));

    test('if its number was old when it was loaded', () {
      expect(measured(FreeSpaces.maxAge).countedUntil, isNull);
      expect(unknown.countedUntil, isNull);
    });

    test('until the list has another number', () {
      const hour = Duration(hours: 1);
      final until = testTime.subtract(hour);
      // The list does not say how old its number is.
      final same = listed(measured(hour), 12);
      expect(same.countedUntil, until);
      expect(listed(same, 12).countedUntil, until);

      final other = listed(same, 13);
      expect(other.countedUntil, isNull);
      expect(other.freeSpaces, FreeSpaces(13, measuredAt: later));
    });
  });

  group('KnownCarPark', () {
    test('keeps its price when the list is loaded again', () {
      final known = listed(detailed(unknown, 12), 40);

      expect(known.detail?.data, testDetail().detail);
      expect(known.listedAt, later);
    });

    test('needs a new price after 24 hours', () {
      bool needsDetailAfter(Duration age) {
        return detailed(unknown, 12).needsDetail(now: testTime.add(age));
      }

      expect(unknown.needsDetail(now: testTime), isTrue);
      expect(needsDetailAfter(Duration.zero), isFalse);
      expect(needsDetailAfter(const Duration(hours: 23, minutes: 59)), isFalse);
      expect(needsDetailAfter(const Duration(hours: 24)), isTrue);
      // The clock of the phone was set back.
      expect(needsDetailAfter(const Duration(minutes: -1)), isTrue);
    });

    test('is as old as its price if that is out of date', () {
      final known = listed(detailed(unknown, 12), 40);

      expect(known.dataFrom(now: later), later);
      expect(known.dataFrom(now: later.add(const Duration(days: 1))), testTime);
      expect(unknown.dataFrom(now: later), testTime);
    });

    test('is as old as the list if that is even older than its price', () {
      final known = unknown.withDetail((data: testDetail(), loadedAt: later));

      expect(known.dataFrom(now: later.add(const Duration(days: 1))), testTime);
    });
  });
}
