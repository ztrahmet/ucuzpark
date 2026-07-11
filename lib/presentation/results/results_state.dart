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
  const ResultsLoaded(this.options);

  /// All car parks within the radius, best first.
  final List<ParkingOption> options;

  @override
  List<Object?> get props => [options];
}

final class ResultsFailed extends ResultsState {
  const ResultsFailed(this.error);

  final ApiException error;

  @override
  List<Object?> get props => [error];
}
