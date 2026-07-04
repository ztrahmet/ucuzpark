part of 'place_search_bloc.dart';

sealed class PlaceSearchState extends Equatable {
  const PlaceSearchState();

  @override
  List<Object> get props => [];
}

/// The text is too short to search for.
final class PlaceSearchIdle extends PlaceSearchState {
  const PlaceSearchIdle();
}

final class PlaceSearchLoading extends PlaceSearchState {
  const PlaceSearchLoading();
}

final class PlaceSearchLoaded extends PlaceSearchState {
  const PlaceSearchLoaded(this.places);

  final List<Place> places;

  @override
  List<Object> get props => [places];
}

final class PlaceSearchFailed extends PlaceSearchState {
  const PlaceSearchFailed(this.error);

  final ApiException error;

  @override
  List<Object> get props => [error];
}
