import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/destination/current_location_cubit.dart';

import '../../helpers/car_parks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockLocationService service;
  late CurrentLocationCubit cubit;

  CurrentLocation locationAt(double latitude) {
    return CurrentLocation(GeoPoint(latitude, 29), foundAt: testTime);
  }

  setUp(() {
    service = MockLocationService();
    cubit = CurrentLocationCubit(service);
    addTearDown(cubit.close);
  });

  group('CurrentLocationCubit', () {
    test('ignores the answer to a search that was cancelled', () async {
      final answers = [
        Completer<CurrentLocation>(),
        Completer<CurrentLocation>(),
      ];
      final waiting = answers.iterator;
      when(service.findCurrentLocation).thenAnswer((_) {
        waiting.moveNext();
        return waiting.current.future;
      });
      unawaited(cubit.find());
      cubit.cancel();
      unawaited(cubit.find());

      answers.first.complete(locationAt(40));
      await pumpEventQueue();
      expect(cubit.state, const CurrentLocationLoading());

      answers.last.complete(locationAt(41));
      await pumpEventQueue();
      expect(cubit.state, CurrentLocationFound(locationAt(41)));
    });

    test('searches only once at a time', () async {
      when(service.findCurrentLocation).thenAnswer((_) async => locationAt(41));

      await Future.wait([cubit.find(), cubit.find()]);

      verify(service.findCurrentLocation).called(1);
    });

    test('ignores an answer after the page was closed', () async {
      final answer = Completer<CurrentLocation>();
      when(service.findCurrentLocation).thenAnswer((_) => answer.future);
      final searching = cubit.find();
      await cubit.close();

      answer.complete(locationAt(41));

      await expectLater(searching, completes);
    });

    test('does not load forever after a mistake in the app', () async {
      when(service.findCurrentLocation).thenThrow(StateError('Mistake'));

      await expectLater(cubit.find(), throwsStateError);
      expect(
        cubit.state,
        const CurrentLocationFailed(LocationProblem.notFound),
      );
    });
  });
}
