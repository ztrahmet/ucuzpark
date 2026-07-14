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
    this.options, {
    this.showUnavailable = false,
    this.isRefreshing = false,
    this.refreshError,
  });

  /// All car parks within the radius, best first.
  final List<ParkingOption> options;

  /// Whether full and closed car parks are shown too.
  final bool showUnavailable;

  final bool isRefreshing;

  /// Why the last refresh failed. [options] are still the older ones then.
  final ApiException? refreshError;

  List<ParkingOption> get visibleOptions => showUnavailable
      ? options
      : options.where((option) => option.isAvailable).toList();

  int get unavailableCount {
    return options.where((option) => !option.isAvailable).length;
  }

  @override
  List<Object?> get props => [
    options,
    showUnavailable,
    isRefreshing,
    refreshError,
  ];
}

final class ResultsFailed extends ResultsState {
  const ResultsFailed(this.error);

  final ApiException error;

  @override
  List<Object?> get props => [error];
}
