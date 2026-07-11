import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockParkingRepository repository;

  final options = [testOption(id: 1), testOption(id: 2)];

  setUp(() => repository = MockParkingRepository());

  ResultsBloc build() => ResultsBloc(repository, testSearch);

  group('ResultsBloc', () {
    blocTest<ResultsBloc, ResultsState>(
      'loads the car parks for its search',
      setUp: () {
        when(
          () => repository.findParking(testSearch),
        ).thenAnswer((_) async => options);
      },
      build: build,
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [const ResultsLoading(), ResultsLoaded(options)],
    );

    for (final error in const [
      NoConnectionException(),
      ServerErrorException(503),
      UnexpectedResponseException(),
    ]) {
      blocTest<ResultsBloc, ResultsState>(
        'reports ${error.runtimeType}',
        setUp: () {
          when(() => repository.findParking(testSearch)).thenThrow(error);
        },
        build: build,
        act: (bloc) => bloc.add(const ResultsRequested()),
        expect: () => [const ResultsLoading(), ResultsFailed(error)],
      );
    }

    blocTest<ResultsBloc, ResultsState>(
      'can try again after an error',
      setUp: () {
        when(
          () => repository.findParking(testSearch),
        ).thenAnswer((_) async => options);
      },
      build: build,
      seed: () => const ResultsFailed(NoConnectionException()),
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [const ResultsLoading(), ResultsLoaded(options)],
    );
  });
}
