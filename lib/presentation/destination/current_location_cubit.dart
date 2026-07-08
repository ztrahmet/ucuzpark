import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

sealed class CurrentLocationState extends Equatable {
  const CurrentLocationState();

  @override
  List<Object> get props => [];
}

final class CurrentLocationIdle extends CurrentLocationState {
  const CurrentLocationIdle();
}

final class CurrentLocationLoading extends CurrentLocationState {
  const CurrentLocationLoading();
}

final class CurrentLocationFound extends CurrentLocationState {
  const CurrentLocationFound(this.location);

  final GeoPoint location;

  @override
  List<Object> get props => [location];
}

final class CurrentLocationFailed extends CurrentLocationState {
  const CurrentLocationFailed(this.problem);

  final LocationProblem problem;

  @override
  List<Object> get props => [problem];
}

class CurrentLocationCubit extends Cubit<CurrentLocationState> {
  CurrentLocationCubit(this._service) : super(const CurrentLocationIdle());

  final LocationService _service;

  Future<void> find() async {
    if (state is CurrentLocationLoading) return;

    emit(const CurrentLocationLoading());
    CurrentLocationState result;
    try {
      result = CurrentLocationFound(await _service.findCurrentLocation());
    } on LocationException catch (error) {
      result = CurrentLocationFailed(error.problem);
    }
    // The page may have been closed in the meantime.
    if (!isClosed) emit(result);
  }
}
