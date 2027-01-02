import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/phone/location_service.dart';
import 'package:ucuzpark/domain/errors/location_exception.dart';
import 'package:ucuzpark/domain/models/destination.dart';

sealed class const CurrentLocationState() extends Equatable {
  @override
  List<Object> get props => [];
}

final class const CurrentLocationIdle() extends CurrentLocationState;

final class const CurrentLocationLoading() extends CurrentLocationState;

final class const CurrentLocationFound(final CurrentLocation location)
    extends CurrentLocationState {
  @override
  List<Object> get props => [location];
}

final class const CurrentLocationFailed(final LocationProblem problem)
    extends CurrentLocationState {
  @override
  List<Object> get props => [problem];
}

class CurrentLocationCubit(final LocationService _service)
    extends Cubit<CurrentLocationState> {
  this : super(const CurrentLocationIdle());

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
    if (state is! CurrentLocationLoading) return;
    _searches++;
    emit(const CurrentLocationIdle());
  }
}
