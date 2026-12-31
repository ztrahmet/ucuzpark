import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';

import '../../helpers/car_parks.dart';

void main() {
  group('CarPark.freeSpaces', () {
    FreeSpaces? freeSpaces(int listed, {required bool hasBeenMeasured}) {
      return testCarPark(listedFreeSpaces: listed)
          .freeSpaces(testTime, hasBeenMeasured: hasBeenMeasured);
    }

    test('does not trust 1 free space, which can mean "no data"', () {
      expect(freeSpaces(1, hasBeenMeasured: false), isNull);
    });

    test('trusts 1 free space if the car park has been measured', () {
      expect(
        freeSpaces(1, hasBeenMeasured: true),
        FreeSpaces(1, measuredAt: testTime),
      );
    });

    test('trusts any other number', () {
      expect(
        freeSpaces(0, hasBeenMeasured: false),
        FreeSpaces(0, measuredAt: testTime),
      );
    });
  });
}
