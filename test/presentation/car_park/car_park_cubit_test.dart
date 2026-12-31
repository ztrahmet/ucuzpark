import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockParkingRepository repository;

  final old = testOption();
  final fresh = testOption(kurus: 18000, freeSpaces: 3);

  setUp(() {
    repository = MockParkingRepository();
  });

  CarParkCubit build() {
    return CarParkCubit(repository, option: old, search: testSearch);
  }

  group('CarParkCubit', () {
    blocTest<CarParkCubit, CarParkState>(
      'shows the known data until the latest data is there',
      setUp: () {
        when(() => repository.refreshOption(old, testSearch))
            .thenAnswer((_) async => fresh);
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        CarParkState(option: old, isLoading: true),
        CarParkState(option: fresh),
      ],
    );

    blocTest<CarParkCubit, CarParkState>(
      'loads only once at a time',
      setUp: () {
        when(() => repository.refreshOption(old, testSearch))
            .thenAnswer((_) async => fresh);
      },
      build: build,
      act: (cubit) => Future.wait([cubit.load(), cubit.load()]),
      verify: (_) {
        verify(() => repository.refreshOption(old, testSearch)).called(1);
      },
    );

    blocTest<CarParkCubit, CarParkState>(
      'keeps the known data when loading fails',
      setUp: () {
        when(() => repository.refreshOption(old, testSearch))
            .thenThrow(const NoConnectionException());
      },
      build: build,
      act: (cubit) => cubit.load(),
      skip: 1,
      expect: () => [
        CarParkState(option: old, error: const NoConnectionException()),
      ],
    );
  });
}
