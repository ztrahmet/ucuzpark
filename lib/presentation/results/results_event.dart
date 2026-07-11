part of 'results_bloc.dart';

sealed class ResultsEvent {
  const ResultsEvent();
}

/// The page was opened, or the user wants to try again after an error.
final class ResultsRequested extends ResultsEvent {
  const ResultsRequested();
}
