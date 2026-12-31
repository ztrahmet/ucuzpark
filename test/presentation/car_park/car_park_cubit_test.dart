import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockParkingRepository repository;

  final saved = testOption();
  final latest = testOption(kurus: 18000, freeSpaces: 3);
  const noConnection = NoConnectionException();

  setUp(() => repository = MockParkingRepository());

  When<Stream<ParkingOption>> whenLoaded() {
    return when(() => repository.findCarPark(7, testSearch));
  }

  CarParkCubit build() {
    return CarParkCubit(repository, carParkId: 7, search: testSearch);
  }

  group('CarParkCubit', () {
    blocTest<CarParkCubit, CarParkState>(
      'shows saved data until the latest is there',
      setUp: () {
        whenLoaded().thenAnswer((_) => Stream.fromIterable([saved, latest]));
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        CarParkLoaded(saved, isRefreshing: true),
        CarParkLoaded(latest, isRefreshing: true),
        CarParkLoaded(latest),
      ],
    );

    blocTest<CarParkCubit, CarParkState>(
      'loads only once at a time',
      setUp: () => whenLoaded().thenAnswer((_) => Stream.value(latest)),
      build: build,
      act: (cubit) => Future.wait([cubit.load(), cubit.load()]),
      verify: (_) {
        verify(() => repository.findCarPark(7, testSearch)).called(1);
      },
    );

    blocTest<CarParkCubit, CarParkState>(
      'keeps saved data when the latest cannot be loaded',
      setUp: () {
        whenLoaded().thenAnswer((_) => savedOnly(saved, noConnection));
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        CarParkLoaded(saved, isRefreshing: true),
        CarParkLoaded(saved, error: noConnection),
      ],
    );

    blocTest<CarParkCubit, CarParkState>(
      'reports an error when there is no saved data, and can try again',
      setUp: () => whenLoaded().thenAnswer((_) => Stream.error(noConnection)),
      build: build,
      act: (cubit) async {
        await cubit.load();
        whenLoaded().thenAnswer((_) => Stream.value(latest));
        await cubit.load();
      },
      expect: () => [
        const CarParkFailed(noConnection),
        const CarParkLoading(),
        CarParkLoaded(latest, isRefreshing: true),
        CarParkLoaded(latest),
      ],
    );

    test('does not load forever after a mistake in the app', () async {
      whenLoaded().thenAnswer((_) => Stream.error(StateError('Mistake')));
      final cubit = build();

      await expectLater(cubit.load(), throwsStateError);
      expect(cubit.state, const CarParkFailed(UnexpectedResponseException()));
    });

    test('stops when the page is closed', () async {
      final answer = StreamController<ParkingOption>();
      whenLoaded().thenAnswer((_) => answer.stream);
      final cubit = build();
      final loading = cubit.load();
      await cubit.close();

      answer.add(latest);

      await expectLater(loading, completes);
      expect(cubit.state, const CarParkLoading());
    });
  });
}
