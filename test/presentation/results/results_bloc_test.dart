import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/run_with_errors.dart';

void main() {
  late FakeParkingRepository repository;
  late ResultsBloc bloc;
  late List<ResultsState> states;

  final options = [testOption(id: 1), testOption(id: 2)];
  final latest = [testOption(id: 1, freeSpaces: 5)];
  final incomplete = [testOption(id: 1), testOption(id: 2, hasDetail: false)];
  final onlyNew = [testOption(id: 2, hasDetail: false)];
  const noConnection = NoConnectionException();

  setUp(() {
    repository = FakeParkingRepository();
    bloc = ResultsBloc(repository, testSearch);
    addTearDown(bloc.close);
    states = [];
    bloc.stream.listen(states.add);
  });

  /// Asks for the latest data and waits until nothing happens any more.
  Future<void> request({bool refresh = false}) async {
    bloc.add(ResultsRequested(refresh: refresh));
    await pumpEventQueue();
  }

  /// Loading ends with [result] and [error] when the completer completes.
  Completer<void> loadSlowly({
    List<ParkingOption>? result,
    ApiException? error,
  }) {
    final done = Completer<void>();
    repository.onLoad = ({required refresh}) async {
      await done.future;
      if (result != null) repository.options = result;
      if (error != null) throw error;
    };
    return done;
  }

  Future<void> finish(Completer<void> loading) async {
    loading.complete();
    await pumpEventQueue();
  }

  group('ResultsBloc', () {
    test('loads the car parks for its search', () async {
      final loading = loadSlowly(result: options);
      await request();
      expect(bloc.state, const ResultsLoading());

      await finish(loading);
      expect(bloc.state, ResultsLoaded(options));
      expect(repository.searches, {testSearch});
      expect(repository.loads, [false]);
    });

    test('shows known data until the latest is there', () async {
      repository.options = options;
      final loading = loadSlowly(result: latest);
      await request();
      expect(bloc.state, ResultsLoaded(options, isRefreshing: true));

      await finish(loading);
      expect(bloc.state, ResultsLoaded(latest));
    });

    test('keeps known data when the latest cannot be loaded', () async {
      repository.options = options;
      await finish(loadSlowly(error: noConnection));
      await request();

      expect(bloc.state, ResultsLoaded(options, error: noConnection));
    });

    test('waits for all prices while it is loading', () async {
      repository.options = incomplete;
      final loading = loadSlowly();
      await request();
      expect(bloc.state, const ResultsLoading());

      repository.options = options;
      expect(bloc.state, ResultsLoaded(options, isRefreshing: true));
      await finish(loading);
    });

    test('shows what there is when some prices cannot be loaded', () async {
      repository.options = incomplete;
      await finish(loadSlowly(error: noConnection));
      await request();

      expect(bloc.state, ResultsLoaded(incomplete, error: noConnection));
    });

    test('fails when no price can be loaded', () async {
      repository.options = onlyNew;
      await finish(loadSlowly(error: noConnection));
      await request();

      expect(bloc.state, const ResultsFailed(noConnection));
    });

    test('knows that nothing is near also without a connection', () async {
      repository.options = [];
      await finish(loadSlowly(error: noConnection));
      await request();

      expect(bloc.state, const ResultsLoaded([], error: noConnection));
    });

    for (final error in const [
      noConnection,
      ServerErrorException(503),
      UnexpectedResponseException(),
    ]) {
      test('reports ${error.runtimeType}', () async {
        await finish(loadSlowly(error: error));
        await request();

        expect(bloc.state, ResultsFailed(error));
      });
    }

    test('can try again after an error', () async {
      await finish(loadSlowly(error: noConnection));
      await request();
      states.clear();
      await finish(loadSlowly(result: options));
      await request();

      expect(states.first, const ResultsLoading());
      expect(bloc.state, ResultsLoaded(options));
    });

    test('does not load forever after a mistake in the app', () async {
      final (state, errors) = await runWithErrors(() async {
        repository.onLoad = ({required refresh}) => throw StateError('Mistake');
        final bloc = ResultsBloc(repository, testSearch)
          ..add(const ResultsRequested());
        await pumpEventQueue();
        return bloc.state;
      });

      expect(state, const ResultsFailed(UnexpectedResponseException()));
      expect(errors, [isA<StateError>()]);
    });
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

    test('shows and hides full and closed car parks', () async {
      repository.options = all;
      await request();

      bloc.add(const ResultsUnavailableToggled(show: true));
      await pumpEventQueue();
      expect(bloc.state, ResultsLoaded(all, showUnavailable: true));

      bloc.add(const ResultsUnavailableToggled(show: false));
      await pumpEventQueue();
      expect(bloc.state, ResultsLoaded(all));
    });

    test('keeps the switch and the old results during a refresh', () async {
      repository.options = all;
      await request();
      final loading = loadSlowly(result: options);
      await request(refresh: true);
      bloc.add(const ResultsUnavailableToggled(show: true));
      await pumpEventQueue();
      expect(
        bloc.state,
        ResultsLoaded(all, showUnavailable: true, isRefreshing: true),
      );

      await finish(loading);
      expect(bloc.state, ResultsLoaded(options, showUnavailable: true));
    });

    test('keeps the old results until a new car park has a price', () async {
      repository.options = options;
      await request();
      final loading = loadSlowly();
      await request(refresh: true);

      repository.options = incomplete;
      expect(bloc.state, ResultsLoaded(options, isRefreshing: true));

      await finish(loading);
      expect(bloc.state, ResultsLoaded(incomplete));
    });

    test('keeps the error until loading succeeds', () async {
      repository.options = all;
      await finish(loadSlowly(error: noConnection));
      await request();
      final loading = loadSlowly();
      await request(refresh: true);
      expect(
        bloc.state,
        ResultsLoaded(all, isRefreshing: true, error: noConnection),
      );

      await finish(loading);
      expect(bloc.state, ResultsLoaded(all));
    });

    test('loads once at a time, but never leaves out a refresh', () async {
      repository.options = options;
      final loading = loadSlowly(result: latest);
      await request();
      await request();
      expect(repository.loads, [false]);

      await request(refresh: true);
      expect(repository.loads, [false, true]);

      await finish(loading);
      expect(bloc.state, ResultsLoaded(latest));
    });

    test('is refreshing until the last of two loads has ended', () async {
      repository.options = options;
      final automatic = loadSlowly();
      await request();
      final refresh = loadSlowly();
      await request(refresh: true);

      await finish(automatic);
      expect(bloc.state, ResultsLoaded(options, isRefreshing: true));
      await finish(refresh);
      expect(bloc.state, ResultsLoaded(options));
    });

    test('keeps the old results until a new search has all prices', () async {
      repository.options = options;
      await request();
      final loading = loadSlowly();
      const wider = ParkingSearch(
        destination: MapPoint(GeoPoint(41, 29)),
        visit: Visit(stay: Duration(hours: 1)),
        radiusInMeters: 3000,
      );
      bloc.add(const ResultsSearchChanged(wider));
      await pumpEventQueue();
      repository.options = incomplete;
      expect(repository.searches, {testSearch, wider});
      expect(bloc.state, ResultsLoaded(options, isRefreshing: true));

      repository.options = latest;
      await finish(loading);
      expect(bloc.state, ResultsLoaded(latest));
    });

    test('loads for a new search even if it is still loading', () async {
      final loading = loadSlowly(result: options);
      await request();
      bloc.add(const ResultsSearchChanged(testSearch));
      await pumpEventQueue();

      expect(repository.loads, hasLength(2));
      await finish(loading);
      expect(bloc.state, ResultsLoaded(options));
    });

    test('judges again for the current time with every request', () async {
      repository.options = options;
      await request();
      await request();
      expect(repository.watched, 2);
      expect(repository.watching, 1);

      await bloc.close();
      expect(repository.watching, 0);
    });

    test('ignores an old error after a refresh has succeeded', () async {
      repository.options = options;
      final automatic = loadSlowly(error: noConnection);
      await request();
      final refresh = loadSlowly(result: latest);
      await request(refresh: true);

      await finish(refresh);
      await finish(automatic);

      expect(bloc.state, ResultsLoaded(latest));
    });

    test('ends quietly when the page is closed meanwhile', () async {
      final loading = loadSlowly(result: options);
      await request();

      final closing = bloc.close();
      await pumpEventQueue();
      await finish(loading);

      await expectLater(closing, completes);
      expect(states, everyElement(const ResultsLoading()));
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
