import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

part 'car_park_state.dart';

/// Shows what is known about one car park and loads the latest.
class CarParkCubit extends Cubit<CarParkState> {
  CarParkCubit(
    this._repository, {
    required this._carParkId,
    required this._search,
  }) : super(const CarParkLoading());

  final ParkingRepository _repository;
  final int _carParkId;
  final ParkingSearch _search;

  StreamSubscription<ParkingOption>? _watching;

  // The state follows from these three, see _update.
  ParkingOption? _option;
  bool _isLoading = false;
  ApiException? _error;

  Future<void> load() async {
    _watch();
    if (_isLoading) return;

    _isLoading = true;
    _update();
    // Stays if anything but an ApiException is thrown. That is a mistake in the
    // app, but the page must not load forever.
    ApiException? error = const UnexpectedResponseException();
    try {
      await _repository.loadCarPark(_carParkId);
      error = null;
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      _isLoading = false;
      _error = error;
      _update();
    }
  }

  /// Watching again judges the same data for the current time.
  void _watch() {
    unawaited(_watching?.cancel());
    _watching = _repository.watchCarPark(_carParkId, _search).listen((option) {
      _option = option;
      _update();
    });
  }

  void _update() {
    // The page may have been closed in the meantime.
    if (isClosed) return;

    if (_option case final option?) {
      emit(CarParkLoaded(option, isRefreshing: _isLoading, error: _error));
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
