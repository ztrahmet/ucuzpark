import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';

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

  final CurrentLocation location;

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

  /// Counts the searches, so that the answer to a cancelled one is ignored.
  int _searches = 0;

  Future<void> find() async {
    if (state is CurrentLocationLoading) return;

    final search = ++_searches;
    emit(const CurrentLocationLoading());
    // Stays if anything but a LocationException is thrown. That is a mistake in
    // the app, but the page must not load forever.
    CurrentLocationState result = const CurrentLocationFailed(
      LocationProblem.notFound,
    );
    try {
      result = CurrentLocationFound(await _service.findCurrentLocation());
    } on LocationException catch (error) {
      result = CurrentLocationFailed(error.problem);
    } finally {
      if (!isClosed && search == _searches) emit(result);
    }
  }

  /// The user wants to choose the destination in another way.
  void cancel() {
    _searches++;
    emit(const CurrentLocationIdle());
  }
}
