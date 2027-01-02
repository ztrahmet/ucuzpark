import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/search/place_search_cubit.dart';

import '../../helpers/mocks.dart';
import '../../helpers/run_with_errors.dart';

// Most are widget tests, as their clock can be moved.
void main() {
  const moda = Place(
    name: 'Moda',
    area: 'Kadıköy',
    location: GeoPoint(40.98, 29.02),
  );

  late MockPlaceRepository repository;
  late PlaceSearchCubit cubit;

  setUp(() {
    repository = MockPlaceRepository();
    when(() => repository.search('Moda')).thenAnswer((_) async => [moda]);
    cubit = PlaceSearchCubit(repository);
    addTearDown(cubit.close);
  });

  group('PlaceSearchCubit', () {
    testWidgets('searches once for the final text while the user types', (
      tester,
    ) async {
      const typing = Duration(milliseconds: 300);
      for (final text in ['Mod', 'Moda', 'Moda ']) {
        cubit.find(text).ignore();
        await tester.pump(typing);
      }
      verifyNever(() => repository.search(any()));

      await tester.pump(typing);
      expect(cubit.state, const PlaceSearchLoaded([moda]));
      verify(() => repository.search('Moda')).called(1);
      verifyNoMoreInteractions(repository);
    });

    testWidgets('does not search for fewer than 3 letters', (tester) async {
      cubit.find(' Mo ').ignore();
      await tester.pump(const Duration(seconds: 1));

      expect(cubit.state, const PlaceSearchIdle());
      verifyZeroInteractions(repository);
    });

    testWidgets('ignores an answer after the text was cleared', (tester) async {
      final slowAnswer = Completer<List<Place>>();
      when(() => repository.search('Moda'))
          .thenAnswer((_) => slowAnswer.future);
      cubit.find('Moda').ignore();
      await tester.pump(const Duration(seconds: 1));
      expect(cubit.state, const PlaceSearchLoading());

      cubit.find('').ignore();
      slowAnswer.complete([moda]);
      await tester.pump();
      expect(cubit.state, const PlaceSearchIdle());
    });

    test('ends quietly when the page is closed meanwhile', () async {
      final searching = cubit.find('Moda');
      await cubit.close();

      await expectLater(searching, completes);
      verifyNever(() => repository.search(any()));
    });

    test('does not load forever after a mistake in the app', () async {
      when(() => repository.search('Moda')).thenThrow(StateError('Mistake'));
      final (state, errors) = await runWithErrors(() async {
        await cubit.find('Moda');
        return cubit.state;
      });
      expect(state, const PlaceSearchFailed(UnexpectedResponseException()));
      expect(errors, [isA<StateError>()]);
    });
  });
}
