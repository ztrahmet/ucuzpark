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
    this.error,
  });

  /// All car parks within the radius, best first.
  final List<ParkingOption> options;

  /// Whether full and closed car parks are shown too.
  final bool showUnavailable;

  final bool isRefreshing;

  /// Why [options] are not the latest data. Null if they are.
  final ApiException? error;

  List<ParkingOption> get visibleOptions => showUnavailable
      ? options
      : options.where((option) => option.isAvailable).toList();

  int get unavailableCount {
    return options.where((option) => !option.isAvailable).length;
  }

  /// The time of the oldest data. There must be at least one option.
  DateTime get dataFrom => options
      .map((option) => option.dataFrom)
      .reduce((a, b) => a.isBefore(b) ? a : b);

  @override
  List<Object?> get props => [options, showUnavailable, isRefreshing, error];
}

final class ResultsFailed extends ResultsState {
  const ResultsFailed(this.error);

  final ApiException error;

  @override
  List<Object?> get props => [error];
}
