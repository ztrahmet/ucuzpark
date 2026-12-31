import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/destination/place_search_bloc.dart';

import '../../helpers/mocks.dart';
import '../../helpers/run_with_errors.dart';

void main() {
  late MockPlaceRepository repository;

  const moda = Place(
    name: 'Moda',
    area: 'Kadıköy',
    location: GeoPoint(40.98, 29.02),
  );
  const pause = PlaceSearchBloc.typingPause;
  const afterPause = Duration(milliseconds: 450);

  setUp(() => repository = MockPlaceRepository());

  PlaceSearchBloc build() => PlaceSearchBloc(repository);

  group('PlaceSearchBloc', () {
    blocTest<PlaceSearchBloc, PlaceSearchState>(
      'finds places after a pause in typing',
      setUp: () {
        when(() => repository.search('Moda')).thenAnswer((_) async => [moda]);
      },
      build: build,
      act: (bloc) => bloc.add(const PlaceSearchTextChanged(' Moda ')),
      wait: afterPause,
      expect: () => const [
        PlaceSearchLoading(),
        PlaceSearchLoaded([moda]),
      ],
    );

    blocTest<PlaceSearchBloc, PlaceSearchState>(
      'searches once for the final text while the user types',
      setUp: () {
        when(() => repository.search('Moda')).thenAnswer((_) async => [moda]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(const PlaceSearchTextChanged('Mod'));
        await Future<void>.delayed(pause ~/ 2);
        bloc.add(const PlaceSearchTextChanged('Moda'));
      },
      wait: afterPause,
      verify: (_) {
        verify(() => repository.search('Moda')).called(1);
        verifyNoMoreInteractions(repository);
      },
    );

    blocTest<PlaceSearchBloc, PlaceSearchState>(
      'does not search for fewer than 3 letters',
      build: build,
      act: (bloc) => bloc.add(const PlaceSearchTextChanged(' Mo ')),
      wait: afterPause,
      expect: () => const [PlaceSearchIdle()],
      verify: (_) => verifyZeroInteractions(repository),
    );

    final slowAnswer = Completer<List<Place>>();
    blocTest<PlaceSearchBloc, PlaceSearchState>(
      'ignores an answer that arrives after the text was cleared',
      setUp: () {
        when(() => repository.search('Moda'))
            .thenAnswer((_) => slowAnswer.future);
      },
      build: build,
      act: (bloc) async {
        bloc.add(const PlaceSearchTextChanged('Moda'));
        await Future<void>.delayed(afterPause);
        bloc.add(const PlaceSearchTextChanged(''));
        await pumpEventQueue();
        slowAnswer.complete([moda]);
      },
      expect: () => const [PlaceSearchLoading(), PlaceSearchIdle()],
    );

    blocTest<PlaceSearchBloc, PlaceSearchState>(
      'reports why a search failed',
      setUp: () {
        when(() => repository.search('Moda'))
            .thenThrow(const NoConnectionException());
      },
      build: build,
      act: (bloc) => bloc.add(const PlaceSearchTextChanged('Moda')),
      wait: afterPause,
      expect: () => const [
        PlaceSearchLoading(),
        PlaceSearchFailed(NoConnectionException()),
      ],
    );

    // Not a blocTest, because that skips "expect" after an uncaught error.
    test('does not load forever after a mistake in the app', () async {
      when(() => repository.search('Moda')).thenThrow(StateError('Mistake'));

      final (states, errors) = await runWithErrors(() async {
        final bloc = build();
        final states = <PlaceSearchState>[];
        bloc.stream.listen(states.add);
        bloc.add(const PlaceSearchTextChanged('Moda'));
        await Future<void>.delayed(afterPause);
        return states;
      });

      expect(states, const [
        PlaceSearchLoading(),
        PlaceSearchFailed(UnexpectedResponseException()),
      ]);
      expect(errors, [isA<StateError>()]);
    });
  });
}
