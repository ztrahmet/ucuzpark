part of 'car_park_cubit.dart';

sealed class CarParkState extends Equatable {
  const CarParkState();

  @override
  List<Object?> get props => [];
}

final class CarParkLoading extends CarParkState {
  const CarParkLoading();
}

final class CarParkLoaded extends CarParkState {
  const CarParkLoaded(this.option, {this.isRefreshing = false, this.error});

  final ParkingOption option;

  final bool isRefreshing;

  /// Why [option] is not the latest data. Null if it is.
  final ApiException? error;

  @override
  List<Object?> get props => [option, isRefreshing, error];
}

final class CarParkFailed extends CarParkState {
  const CarParkFailed(this.error);

  final ApiException error;

  @override
  List<Object?> get props => [error];
}
