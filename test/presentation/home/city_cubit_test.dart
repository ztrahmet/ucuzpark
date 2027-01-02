import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/home/city_cubit.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';

void main() {
  test('CityState is as old as its latest list', () {
    final latest = testTime.add(const Duration(hours: 1));
    final state = CityState(
      // The first one is of a service that did not answer the last time.
      options: [
        testOption(),
        testOption(id: 8, listedAt: latest),
      ],
    );
    expect(state.listedAt, latest);
    expect(const CityState().listedAt, isNull);
  });

  test('CityCubit watches only once, however often it loads', () async {
    final repository = FakeParkingRepository(options: [testOption()]);
    final cubit = CityCubit(repository);
    await cubit.load();
    await cubit.load();
    await pumpEventQueue();
    expect(cubit.state.options, hasLength(1));
    expect(repository.watching, 1);

    await cubit.close();
    expect(repository.watching, 0);
  });
}
