part of 'results_bloc.dart';

sealed class ResultsState extends Equatable {
  const ResultsState();

  @override
  List<Object?> get props => [];
}

final class ResultsLoading extends ResultsState {
  const ResultsLoading();
}

final class ResultsLoaded extends ResultsState {
  const ResultsLoaded(
    this.results, {
    this.showUnavailable = false,
    this.isRefreshing = false,
  });

  final ParkingResults results;

  /// Whether full and closed car parks are shown too.
  final bool showUnavailable;

  final bool isRefreshing;

  List<ParkingOption> get visibleOptions => showUnavailable
      ? results.options
      : results.options.where((option) => option.isAvailable).toList();

  int get unavailableCount {
    return results.options.where((option) => !option.isAvailable).length;
  }

  @override
  List<Object?> get props => [results, showUnavailable, isRefreshing];
}

final class ResultsFailed extends ResultsState {
  const ResultsFailed(this.error);

  final ApiException error;

  @override
  List<Object?> get props => [error];
}
