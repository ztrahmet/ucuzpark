import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_results.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockParkingRepository repository;

  final options = [testOption(id: 1), testOption(id: 2)];
  final results = testResults(options);

  setUp(() => repository = MockParkingRepository());

  ResultsBloc build() => ResultsBloc(repository, testSearch);

  group('ResultsBloc', () {
    blocTest<ResultsBloc, ResultsState>(
      'loads the car parks for its search',
      setUp: () {
        when(() => repository.findParking(testSearch))
            .thenAnswer((_) async => results);
      },
      build: build,
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [const ResultsLoading(), ResultsLoaded(results)],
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
        when(() => repository.findParking(testSearch))
            .thenAnswer((_) async => results);
      },
      build: build,
      seed: () => const ResultsFailed(NoConnectionException()),
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [const ResultsLoading(), ResultsLoaded(results)],
    );
  });

  group('ResultsBloc with loaded results', () {
    final full = testOption(id: 3, freeSpaces: 0);
    final closed = testOption(id: 4, openingStatus: OpeningStatus.closed);
    final all = testResults([...options, full, closed]);

    When<Future<ParkingResults>> whenRefreshed() {
      return when(() => repository.findParking(testSearch, refresh: true));
    }

    test('hides full and closed car parks by default', () {
      final state = ResultsLoaded(all);

      expect(state.visibleOptions, options);
      expect(state.unavailableCount, 2);
      expect(
        ResultsLoaded(all, showUnavailable: true).visibleOptions,
        all.options,
      );
    });

    blocTest<ResultsBloc, ResultsState>(
      'shows and hides full and closed car parks',
      build: build,
      seed: () => ResultsLoaded(all),
      act: (bloc) => bloc
        ..add(const ResultsUnavailableToggled(show: true))
        ..add(const ResultsUnavailableToggled(show: false)),
      expect: () => [
        ResultsLoaded(all, showUnavailable: true),
        ResultsLoaded(all),
      ],
    );

    blocTest<ResultsBloc, ResultsState>(
      'keeps the old results visible while it refreshes',
      setUp: () => whenRefreshed().thenAnswer((_) async => results),
      build: build,
      seed: () => ResultsLoaded(all, showUnavailable: true),
      act: (bloc) => bloc.add(const ResultsRefreshed()),
      expect: () => [
        ResultsLoaded(all, showUnavailable: true, isRefreshing: true),
        ResultsLoaded(results, showUnavailable: true),
      ],
    );

    blocTest<ResultsBloc, ResultsState>(
      'keeps recent free spaces when it refreshes by itself',
      setUp: () {
        when(() => repository.findParking(testSearch))
            .thenAnswer((_) async => results);
      },
      build: build,
      seed: () => ResultsLoaded(all),
      act: (bloc) => bloc.add(const ResultsRefreshed(isAutomatic: true)),
      expect: () => [
        ResultsLoaded(all, isRefreshing: true),
        ResultsLoaded(results),
      ],
    );

    blocTest<ResultsBloc, ResultsState>(
      'keeps the old results when a refresh fails',
      setUp: () => whenRefreshed().thenThrow(const NoConnectionException()),
      build: build,
      seed: () => ResultsLoaded(all),
      act: (bloc) => bloc.add(const ResultsRefreshed()),
      expect: () => [
        ResultsLoaded(all, isRefreshing: true),
        ResultsLoaded(all.withError(const NoConnectionException())),
      ],
    );

    final answer = Completer<ParkingResults>();
    blocTest<ResultsBloc, ResultsState>(
      'keeps the switch as the user set it during a refresh',
      setUp: () => whenRefreshed().thenAnswer((_) => answer.future),
      build: build,
      seed: () => ResultsLoaded(all),
      act: (bloc) async {
        bloc
          ..add(const ResultsRefreshed())
          ..add(const ResultsRefreshed())
          ..add(const ResultsUnavailableToggled(show: true));
        await pumpEventQueue();
        answer.complete(results);
      },
      expect: () => [
        ResultsLoaded(all, isRefreshing: true),
        ResultsLoaded(all, showUnavailable: true, isRefreshing: true),
        ResultsLoaded(results, showUnavailable: true),
      ],
      verify: (_) {
        verify(() => repository.findParking(testSearch, refresh: true))
            .called(1);
      },
    );
  });
}
