part of 'results_bloc.dart';

sealed class ResultsEvent {
  const ResultsEvent();
}

/// The page should show the latest data: it was opened, the user came back to
/// it, or wants to try again.
final class ResultsRequested extends ResultsEvent {
  const ResultsRequested({this.refresh = false});

  /// Whether to load free spaces again even if they are recent.
  final bool refresh;
}

/// The user changed the search on the page.
final class ResultsSearchChanged extends ResultsEvent {
  const ResultsSearchChanged(this.search);

  final ParkingSearch search;
}

final class _ResultsWatched extends ResultsEvent {
  const _ResultsWatched();
}

final class ResultsUnavailableToggled extends ResultsEvent {
  const ResultsUnavailableToggled({required this.show});

  final bool show;
}
