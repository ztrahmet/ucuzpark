import 'package:flutter_test/flutter_test.dart';

import '../../helpers/car_parks.dart';

void main() {
  test('free spaces are outdated after 30 minutes or without a time', () {
    // Updated at 09:00.
    final detail = testCarParkDetail();
    final updatedAt = detail.updatedAt!;

    expect(detail.areFreeSpacesOutdated(updatedAt), isFalse);
    expect(
      detail.areFreeSpacesOutdated(updatedAt.add(const Duration(minutes: 30))),
      isFalse,
    );
    expect(
      detail.areFreeSpacesOutdated(
        updatedAt.add(const Duration(minutes: 30, seconds: 1)),
      ),
      isTrue,
    );
    expect(
      testCarParkDetail(freeSpaces: null).areFreeSpacesOutdated(updatedAt),
      isTrue,
    );
  });
}
