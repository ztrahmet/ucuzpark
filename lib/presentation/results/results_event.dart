part of 'results_bloc.dart';

sealed class ResultsEvent {
  const ResultsEvent();
}

/// The page was opened, or the user wants to try again after an error.
final class ResultsRequested extends ResultsEvent {
  const ResultsRequested();
}

/// The user pulled the list down, or came back to the app.
final class ResultsRefreshed extends ResultsEvent {
  const ResultsRefreshed({this.isAutomatic = false});

  /// Whether the user did not ask for it. Recent free spaces are kept then.
  final bool isAutomatic;
}

final class ResultsUnavailableToggled extends ResultsEvent {
  const ResultsUnavailableToggled({required this.show});

  final bool show;
}
