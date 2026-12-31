import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';
import '../../helpers/run_with_errors.dart';

void main() {
  late MockParkingRepository repository;

  final options = [testOption(id: 1), testOption(id: 2)];
  const noConnection = NoConnectionException();

  setUp(() => repository = MockParkingRepository());

  ResultsBloc build() => ResultsBloc(repository, testSearch);

  When<Stream<List<ParkingOption>>> whenRequested({bool refresh = false}) {
    return when(() => repository.findParking(testSearch, refresh: refresh));
  }

  group('ResultsBloc', () {
    blocTest<ResultsBloc, ResultsState>(
      'loads the car parks for its search',
      setUp: () => whenRequested().thenAnswer((_) => Stream.value(options)),
      build: build,
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [
        ResultsLoaded(options, isRefreshing: true),
        ResultsLoaded(options),
      ],
    );

    final latest = [testOption(id: 1, freeSpaces: 5)];
    blocTest<ResultsBloc, ResultsState>(
      'shows saved data until the latest is there',
      setUp: () {
        whenRequested().thenAnswer(
          (_) => Stream.fromIterable([options, latest]),
        );
      },
      build: build,
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [
        ResultsLoaded(options, isRefreshing: true),
        ResultsLoaded(latest, isRefreshing: true),
        ResultsLoaded(latest),
      ],
    );

    blocTest<ResultsBloc, ResultsState>(
      'keeps saved data when the latest cannot be loaded',
      setUp: () {
        whenRequested().thenAnswer((_) => savedOnly(options, noConnection));
      },
      build: build,
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [
        ResultsLoaded(options, isRefreshing: true),
        ResultsLoaded(options, error: noConnection),
      ],
    );

    for (final error in const [
      noConnection,
      ServerErrorException(503),
      UnexpectedResponseException(),
    ]) {
      blocTest<ResultsBloc, ResultsState>(
        'reports ${error.runtimeType}',
        setUp: () => whenRequested().thenAnswer((_) => Stream.error(error)),
        build: build,
        act: (bloc) => bloc.add(const ResultsRequested()),
        expect: () => [ResultsFailed(error)],
      );
    }

    // Not a blocTest, because that skips "expect" after an uncaught error.
    test('does not load forever after a mistake in the app', () async {
      whenRequested().thenAnswer((_) => Stream.error(StateError('Mistake')));

      final (states, errors) = await runWithErrors(() async {
        final bloc = build();
        final states = <ResultsState>[];
        bloc.stream.listen(states.add);
        bloc.add(const ResultsRequested());
        await pumpEventQueue();
        return states;
      });

      expect(states, const [ResultsFailed(UnexpectedResponseException())]);
      expect(errors, [isA<StateError>()]);
    });

    blocTest<ResultsBloc, ResultsState>(
      'can try again after an error',
      setUp: () => whenRequested().thenAnswer((_) => Stream.value(options)),
      build: build,
      seed: () => const ResultsFailed(noConnection),
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [
        const ResultsLoading(),
        ResultsLoaded(options, isRefreshing: true),
        ResultsLoaded(options),
      ],
    );
  });

  group('ResultsBloc with loaded results', () {
    final full = testOption(id: 3, freeSpaces: 0);
    final closed = testOption(id: 4, openingStatus: OpeningStatus.closed);
    final all = [...options, full, closed];

    test('hides full and closed car parks by default', () {
      final state = ResultsLoaded(all);

      expect(state.visibleOptions, options);
      expect(state.unavailableCount, 2);
      expect(ResultsLoaded(all, showUnavailable: true).visibleOptions, all);
    });

    blocTest<ResultsBloc, ResultsState>(
      'shows and hides full and closed car parks',
      build: build,
      seed: () => ResultsLoaded(all, error: noConnection),
      act: (bloc) => bloc
        ..add(const ResultsUnavailableToggled(show: true))
        ..add(const ResultsUnavailableToggled(show: false)),
      expect: () => [
        ResultsLoaded(all, showUnavailable: true, error: noConnection),
        ResultsLoaded(all, error: noConnection),
      ],
    );

    blocTest<ResultsBloc, ResultsState>(
      'keeps the old results visible while it refreshes',
      setUp: () {
        whenRequested(refresh: true).thenAnswer((_) => Stream.value(options));
      },
      build: build,
      seed: () => ResultsLoaded(all, showUnavailable: true),
      act: (bloc) => bloc.add(const ResultsRequested(refresh: true)),
      expect: () => [
        ResultsLoaded(all, showUnavailable: true, isRefreshing: true),
        ResultsLoaded(options, showUnavailable: true, isRefreshing: true),
        ResultsLoaded(options, showUnavailable: true),
      ],
    );

    blocTest<ResultsBloc, ResultsState>(
      'keeps the old results when a refresh fails again',
      setUp: () {
        whenRequested(refresh: true)
            .thenAnswer((_) => Stream.error(noConnection));
      },
      build: build,
      seed: () => ResultsLoaded(all, error: noConnection),
      act: (bloc) => bloc.add(const ResultsRequested(refresh: true)),
      expect: () => [
        ResultsLoaded(all, isRefreshing: true, error: noConnection),
        ResultsLoaded(all, error: noConnection),
      ],
    );

    final answer = StreamController<List<ParkingOption>>();
    blocTest<ResultsBloc, ResultsState>(
      'keeps the switch as the user set it during a refresh',
      setUp: () {
        whenRequested(refresh: true).thenAnswer((_) => answer.stream);
      },
      build: build,
      seed: () => ResultsLoaded(all),
      act: (bloc) async {
        bloc
          ..add(const ResultsRequested(refresh: true))
          ..add(const ResultsRequested())
          ..add(const ResultsUnavailableToggled(show: true));
        await pumpEventQueue();
        answer.add(options);
        await answer.close();
      },
      expect: () => [
        ResultsLoaded(all, isRefreshing: true),
        ResultsLoaded(all, showUnavailable: true, isRefreshing: true),
        ResultsLoaded(options, showUnavailable: true, isRefreshing: true),
        ResultsLoaded(options, showUnavailable: true),
      ],
      verify: (_) {
        verify(() => repository.findParking(testSearch, refresh: true))
            .called(1);
        verifyNoMoreInteractions(repository);
      },
    );

    final automatic = StreamController<List<ParkingOption>>();
    final newest = [testOption(id: 1, freeSpaces: 5)];
    blocTest<ResultsBloc, ResultsState>(
      'refreshes afterwards when asked to while it is loading',
      setUp: () {
        whenRequested().thenAnswer((_) => automatic.stream);
        whenRequested(refresh: true).thenAnswer((_) => Stream.value(newest));
      },
      build: build,
      seed: () => ResultsLoaded(options),
      act: (bloc) async {
        bloc
          ..add(const ResultsRequested())
          ..add(const ResultsRequested(refresh: true));
        await pumpEventQueue();
        automatic.addError(noConnection);
      },
      // It keeps refreshing until the end, like the indicator on the page.
      expect: () => [
        ResultsLoaded(options, isRefreshing: true, error: noConnection),
        ResultsLoaded(newest, isRefreshing: true),
        ResultsLoaded(newest),
      ],
    );

    test('stops when the page is closed before it refreshed', () async {
      final answer = StreamController<List<ParkingOption>>();
      whenRequested().thenAnswer((_) => answer.stream);
      final bloc = build()
        ..add(const ResultsRequested())
        ..add(const ResultsRequested(refresh: true));
      await pumpEventQueue();

      await bloc.close();

      verifyNever(() => repository.findParking(testSearch, refresh: true));
    });

    test('dates the results by their oldest data', () {
      final results = ResultsLoaded([
        testOption(id: 1),
        testOption(id: 2, dataFrom: DateTime.utc(2026, 6, 13)),
      ]);

      expect(results.dataFrom, DateTime.utc(2026, 6, 13));
    });
  });
}
