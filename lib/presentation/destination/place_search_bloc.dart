import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';

part 'place_search_event.dart';
part 'place_search_state.dart';

/// Searches for places while the user is typing.
class PlaceSearchBloc extends Bloc<PlaceSearchEvent, PlaceSearchState> {
  PlaceSearchBloc(this._repository) : super(const PlaceSearchIdle()) {
    // A new text cancels the search for the previous one.
    on<PlaceSearchTextChanged>(_onTextChanged, transformer: restartable());
  }

  static const minTextLength = 3;
  static const typingPause = Duration(milliseconds: 400);

  final PlaceRepository _repository;

  Future<void> _onTextChanged(
    PlaceSearchTextChanged event,
    Emitter<PlaceSearchState> emit,
  ) async {
    final text = event.text.trim();
    if (text.length < minTextLength) return emit(const PlaceSearchIdle());

    await Future<void>.delayed(typingPause);
    if (emit.isDone) return;

    emit(const PlaceSearchLoading());
    // Stays if anything but an ApiException is thrown. That is a mistake in the
    // app, but the page must not load forever.
    PlaceSearchState result = const PlaceSearchFailed(
      UnexpectedResponseException(),
    );
    try {
      result = PlaceSearchLoaded(await _repository.search(text));
    } on ApiException catch (error) {
      result = PlaceSearchFailed(error);
    } finally {
      emit(result);
    }
  }
}
