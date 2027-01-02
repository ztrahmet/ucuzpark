import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/errors/error_of.dart';

sealed class const CarParkState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const CarParkLoading() extends CarParkState;

final class const CarParkLoaded(
  final ParkingOption option, {

  /// Why [option] is not the latest data. Null if it is.
  final ApiException? error,
}) extends CarParkState {
  @override
  List<Object?> get props => [option, error];
}

final class const CarParkFailed(final ApiException error) extends CarParkState {
  @override
  List<Object?> get props => [error];
}

/// For whom a car park is judged.
typedef CarParkQuery = ({
  Visit visit,
  GeoPoint? destination,
  bool usesParkAndRide,
});

/// Shows what is known about one car park and loads the latest. It can start
/// with what another page already knows.
class CarParkCubit(
  final ParkingRepository _repository, {
  required final int carParkId,
  required var CarParkQuery _query,
  ParkingOption? known,
}) extends Cubit<CarParkState> {
  this : super(known == null ? const CarParkLoading() : CarParkLoaded(known));

  StreamSubscription<ParkingOption>? _watching;

  // The state follows from these three, see _update.
  ParkingOption? _option = known;
  bool _isLoading = false;
  ApiException? _error;

  /// The user changed the search while the page is open.
  void change(CarParkQuery query) {
    _query = query;
    judgeAgain();
  }

  Future<void> load() async {
    judgeAgain();
    if (_isLoading) return;

    _isLoading = true;
    _update();
    _error = await errorOf(() => _repository.loadCarPark(carParkId));
    _isLoading = false;
    _update();
  }

  /// Follows the clock, and tries again if loading has failed.
  void askAgain() {
    _error == null ? judgeAgain() : load().ignore();
  }

  /// Judges the known data for the current time.
  void judgeAgain() {
    final (:visit, :destination, :usesParkAndRide) = _query;
    unawaited(_watching?.cancel());
    _watching = _repository
        .watchCarPark(
          carParkId,
          visit,
          destination: destination,
          usesParkAndRide: usesParkAndRide,
        )
        .listen((option) {
          _option = option;
          _update();
        });
  }

  void _update() {
    // The page may have been closed in the meantime.
    if (isClosed) return;

    if (_option case final option?) {
      emit(CarParkLoaded(option, error: _error));
    } else if (_isLoading) {
      emit(const CarParkLoading());
    } else {
      emit(CarParkFailed(_error ?? const UnexpectedResponseException()));
    }
  }

  @override
  Future<void> close() async {
    await _watching?.cancel();
    await super.close();
  }
}
