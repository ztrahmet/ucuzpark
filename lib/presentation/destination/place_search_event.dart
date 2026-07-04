part of 'place_search_bloc.dart';

sealed class PlaceSearchEvent {
  const PlaceSearchEvent();
}

final class PlaceSearchTextChanged extends PlaceSearchEvent {
  const PlaceSearchTextChanged(this.text);

  final String text;
}
