import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/presentation/errors/error_of.dart';

sealed class const PlaceSearchState() extends Equatable {
  @override
  List<Object> get props => [];
}

/// The text is too short to search for.
final class const PlaceSearchIdle() extends PlaceSearchState;

final class const PlaceSearchLoading() extends PlaceSearchState;

final class const PlaceSearchLoaded(final List<Place> places)
    extends PlaceSearchState {
  @override
  List<Object> get props => [places];
}

final class const PlaceSearchFailed(final ApiException error)
    extends PlaceSearchState {
  @override
  List<Object> get props => [error];
}

/// Searches for places while the user is typing.
class PlaceSearchCubit(final PlaceRepository _repository)
    extends Cubit<PlaceSearchState> {
  this : super(const PlaceSearchIdle());

  static const minTextLength = 3;
  static const typingPause = Duration(milliseconds: 400);

  /// Counts the searches, so that the answer to an older one is ignored.
  int _searches = 0;

  Future<void> find(String text) async {
    final search = ++_searches;
    bool isOver() => isClosed || search != _searches;

    final query = text.trim();
    if (query.length < minTextLength) return emit(const PlaceSearchIdle());

    await Future<void>.delayed(typingPause);
    if (isOver()) return;

    emit(const PlaceSearchLoading());
    var places = const <Place>[];
    final error = await errorOf(() async {
      places = await _repository.search(query);
    });
    if (isOver()) return;
    emit(error == null ? PlaceSearchLoaded(places) : PlaceSearchFailed(error));
  }
}
