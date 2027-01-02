import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';
import '../../helpers/run_with_errors.dart';

void main() {
  late FakeParkingRepository repository;
  late CarParkCubit cubit;

  final known = testOption();
  final latest = testOption(kurus: 18000, freeSpaces: 3);
  const noConnection = NoConnectionException();

  setUp(() {
    repository = FakeParkingRepository();
    cubit = CarParkCubit(
      repository,
      carParkId: 7,
      query: (
        visit: testSearch.visit,
        destination: null,
        usesParkAndRide: false,
      ),
    );
    addTearDown(cubit.close);
  });

  void failLoading() {
    repository.onLoad = ({required refresh}) async => throw noConnection;
  }

  group('CarParkCubit', () {
    test('judges again for another visit without loading', () async {
      repository.options = [known];
      await cubit.load();
      cubit.change((
        visit: const Visit(stay: Duration(hours: 1)),
        destination: null,
        usesParkAndRide: true,
      ));
      expect(repository.loads, hasLength(1));
      // Nobody watches for the old visit, or after the page was closed.
      expect(repository.watching, 1);
      await cubit.close();
      expect(repository.watching, 0);
    });

    test('loads only once at a time', () async {
      repository.options = [known];

      await Future.wait([cubit.load(), cubit.load()]);

      expect(repository.loads, hasLength(1));
    });

    test('only loads again by itself after an error', () async {
      repository.options = [known];
      failLoading();
      await cubit.load();

      repository.onLoad = ({required refresh}) async {};
      cubit.askAgain();
      await pumpEventQueue();
      expect(cubit.state, CarParkLoaded(known));
      expect(repository.loads, hasLength(2));

      cubit.askAgain();
      await pumpEventQueue();
      expect(repository.loads, hasLength(2));
    });

    test('does not load forever after a mistake in the app', () async {
      repository.onLoad = ({required refresh}) => throw StateError('Mistake');

      final (state, errors) = await runWithErrors(() async {
        await cubit.load();
        return cubit.state;
      });
      expect(state, const CarParkFailed(UnexpectedResponseException()));
      expect(errors, [isA<StateError>()]);
    });

    test('ends quietly when the page is closed meanwhile', () async {
      final done = Completer<void>();
      repository.onLoad = ({required refresh}) => done.future;
      final loading = cubit.load();
      await cubit.close();

      repository.options = [latest];
      done.complete();

      await expectLater(loading, completes);
      expect(cubit.state, const CarParkLoading());
    });
  });
}
