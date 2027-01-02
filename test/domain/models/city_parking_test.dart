import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/city_parking.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';

import '../../helpers/car_parks.dart';

void main() {
  final later = testTime.add(const Duration(hours: 1));

  List<ListedCarPark> list(List<int> ids, {int freeSpaces = 40}) => [
    for (final id in ids)
      (carPark: testCarPark(id: id), freeSpaces: freeSpaces),
  ];

  final city = const CityParking.unknown().withList((
    data: list([1, 2, 3]),
    loadedAt: testTime,
  ));

  group('CityParking', () {
    test('forgets car parks that are no longer in the list', () {
      final updated = city
          .withDetail(1, (data: testDetail(), loadedAt: testTime))
          .withList((data: list([1], freeSpaces: 3), loadedAt: later));

      expect(updated.listedAt, later);
      expect(updated[2], isNull);
      expect(updated[1]?.detail, isNotNull);
      expect(updated[1]?.freeSpaces?.count, 3);
    });

    test('keeps car parks whose source did not answer', () {
      final updated = city.withList((
        data: list([1]),
        loadedAt: later,
      ), keepIf: (carPark) => carPark.id == 2);

      expect(updated[2], city[2]);
      expect(updated[3], isNull);
    });

    test('ignores the detail of a car park that has left the list', () {
      final answer = (data: testDetail(), loadedAt: testTime);

      expect(city.withDetail(99, answer), city);
    });
  });
}
