import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/results/results_cubit.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/run_with_errors.dart';

void main() {
  late FakeParkingRepository repository;
  late ResultsCubit cubit;
  late List<ResultsState> states;

  final options = [testOption(id: 1), testOption(id: 2)];
  final latest = [testOption(id: 1, freeSpaces: 5)];
  final incomplete = [testOption(id: 1), testOption(id: 2, hasDetail: false)];
  const noConnection = NoConnectionException();
  const elsewhere = ParkingSearch(
    destination: MapPoint(GeoPoint(41.1, 28.9)),
    visit: Visit(stay: Duration(hours: 3)),
    radiusInMeters: 1000,
  );

  setUp(() {
    repository = FakeParkingRepository();
    cubit = ResultsCubit(repository, testSearch);
    addTearDown(cubit.close);
    states = [];
    cubit.stream.listen(states.add);
  });

  /// Asks for the latest data and waits until nothing happens any more.
  Future<void> request({bool refresh = false}) async {
    cubit.load(refresh: refresh).ignore();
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

  group('ResultsCubit', () {
    test('shows known data until the latest is there', () async {
      repository.options = options;
      final loading = loadSlowly(result: latest);
      await request();
      expect(cubit.state, ResultsLoaded(options));

      await finish(loading);
      expect(cubit.state, ResultsLoaded(latest));
    });

    test('waits for all prices while it is loading', () async {
      repository.options = incomplete;
      final loading = loadSlowly();
      await request();
      expect(cubit.state, const ResultsLoading());

      repository.options = options;
      expect(cubit.state, ResultsLoaded(options));
      await finish(loading);
    });

    test('waits for a good match while it is loading', () async {
      final unusable = [testOption(id: 1, freeSpaces: 0)];
      repository.options = unusable;
      final loading = loadSlowly(result: options);
      await request();
      expect(cubit.state, const ResultsLoading());

      await finish(loading);
      expect(cubit.state, ResultsLoaded(options));

      repository
        ..onLoad = ({required refresh}) async {}
        ..options = unusable;
      await request();
      expect(cubit.state, ResultsLoaded(unusable));
    });

    test('shows what there is when some prices cannot be loaded', () async {
      repository.options = incomplete;
      await finish(loadSlowly(error: noConnection));
      await request();

      expect(cubit.state, ResultsLoaded(incomplete, error: noConnection));
    });

    test('fails when no price can be loaded', () async {
      repository.options = [testOption(hasDetail: false)];
      await finish(loadSlowly(error: noConnection));
      await request();

      expect(cubit.state, const ResultsFailed(noConnection));
    });

    test('does not load forever after a mistake in the app', () async {
      final (state, errors) = await runWithErrors(() async {
        repository.onLoad = ({required refresh}) => throw StateError('Mistake');
        final cubit = ResultsCubit(repository, testSearch)..load().ignore();
        await pumpEventQueue();
        return cubit.state;
      });

      expect(state, const ResultsFailed(UnexpectedResponseException()));
      expect(errors, [isA<StateError>()]);
    });
  });

  group('ResultsCubit with loaded results', () {
    test('keeps the error until loading succeeds', () async {
      repository.options = options;
      await finish(loadSlowly(error: noConnection));
      await request();
      final loading = loadSlowly();
      await request(refresh: true);
      expect(cubit.state, ResultsLoaded(options, error: noConnection));

      await finish(loading);
      expect(cubit.state, ResultsLoaded(options));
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
      expect(cubit.state, ResultsLoaded(latest));
    });

    test('keeps the old results until a wider search has all prices', () async {
      repository.options = options;
      await request();
      final wider = ParkingSearch(
        destination: testSearch.destination,
        visit: testSearch.visit,
        radiusInMeters: 3000,
      );
      repository.know(wider, [...options, testOption(id: 3, hasDetail: false)]);
      final loading = loadSlowly();
      cubit.change(wider).ignore();
      await pumpEventQueue();
      expect(cubit.state, ResultsLoaded(options));

      final all = [...options, testOption(id: 3)];
      repository.know(wider, all);
      await finish(loading);
      expect(cubit.state, ResultsLoaded(all));
    });

    test('shows nothing of the old destination for a new one', () async {
      repository
        ..options = options
        ..know(elsewhere, [testOption(id: 3, hasDetail: false)]);
      await request();
      final loading = loadSlowly(error: noConnection);
      cubit.change(elsewhere).ignore();
      await pumpEventQueue();
      expect(cubit.state, const ResultsLoading());

      await finish(loading);
      expect(cubit.state, const ResultsFailed(noConnection));
    });

    test('judges what it shows for a new visit at once', () async {
      const overnight = ParkingSearch(
        destination: MapPoint(GeoPoint(41, 29)),
        visit: Visit(stay: Duration(hours: 24)),
        radiusInMeters: 1000,
      );
      final longer = testOption(id: 2, kurus: 30000);
      repository
        ..options = options
        ..know(overnight, [longer, testOption(id: 3, hasDetail: false)]);
      await request();
      loadSlowly();
      cubit.change(overnight).ignore();
      await pumpEventQueue();

      // The third one waits for its price.
      expect(cubit.state, ResultsLoaded([longer]));
    });

    test('loads for a new search even if it is still loading', () async {
      final loading = loadSlowly(result: options);
      await request();
      cubit.change(elsewhere).ignore();
      await pumpEventQueue();

      expect(repository.loads, hasLength(2));
      await finish(loading);
      expect(cubit.state, ResultsLoaded(options));
    });

    test('judges again for the current time with every request', () async {
      repository.options = options;
      await request();
      await request();
      expect(repository.watched, 2);
      expect(repository.watching, 1);

      await cubit.close();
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

      expect(cubit.state, ResultsLoaded(latest));
    });

    test('ends quietly when the page is closed meanwhile', () async {
      final loading = loadSlowly(result: options);
      await request();

      final closing = cubit.close();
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
