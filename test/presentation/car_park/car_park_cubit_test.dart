import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/fake_parking_repository.dart';

void main() {
  late FakeParkingRepository repository;
  late CarParkCubit cubit;

  final known = testOption();
  final latest = testOption(kurus: 18000, freeSpaces: 3);
  const noConnection = NoConnectionException();

  setUp(() {
    repository = FakeParkingRepository();
    cubit = CarParkCubit(repository, carParkId: 7, search: testSearch);
    addTearDown(cubit.close);
  });

  void failLoading() {
    repository.onLoad = ({required refresh}) async => throw noConnection;
  }

  group('CarParkCubit', () {
    test('shows known data until the latest is there', () async {
      repository.options = [known];
      repository.onLoad = ({required refresh}) async {
        await pumpEventQueue();
        repository.options = [latest];
      };

      final loading = cubit.load();
      await pumpEventQueue(times: 1);
      expect(cubit.state, CarParkLoaded(known, isRefreshing: true));

      await loading;
      expect(cubit.state, CarParkLoaded(latest));
      expect(repository.searches, {testSearch});
    });

    test('judges again for the current time with every load', () async {
      repository.options = [known];
      await cubit.load();
      await cubit.load();
      expect(repository.watched, 2);
      expect(repository.watching, 1);

      await cubit.close();
      expect(repository.watching, 0);
    });

    test('loads only once at a time', () async {
      repository.options = [known];

      await Future.wait([cubit.load(), cubit.load()]);

      expect(repository.loads, hasLength(1));
    });

    test('keeps known data when the latest cannot be loaded', () async {
      repository.options = [known];
      failLoading();
      await cubit.load();

      expect(cubit.state, CarParkLoaded(known, error: noConnection));
    });

    test('reports an error when nothing is known, and can try again', () async {
      failLoading();
      await cubit.load();
      expect(cubit.state, const CarParkFailed(noConnection));

      repository.onLoad = ({required refresh}) async {
        expect(cubit.state, const CarParkLoading());
        repository.options = [latest];
      };
      await cubit.load();
      expect(cubit.state, CarParkLoaded(latest));
    });

    test('does not load forever after a mistake in the app', () async {
      repository.onLoad = ({required refresh}) => throw StateError('Mistake');

      await expectLater(cubit.load(), throwsStateError);
      expect(cubit.state, const CarParkFailed(UnexpectedResponseException()));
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
