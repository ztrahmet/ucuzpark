import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

part 'car_park_state.dart';

/// Shows the saved data of one car park and loads the latest.
class CarParkCubit extends Cubit<CarParkState> {
  CarParkCubit(
    this._repository, {
    required this._carParkId,
    required this._search,
  }) : super(const CarParkLoading());

  final ParkingRepository _repository;
  final int _carParkId;
  final ParkingSearch _search;

  bool _isLoading = false;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    if (state is CarParkFailed) emit(const CarParkLoading());

    ApiException? error;
    try {
      final options = _repository.findCarPark(_carParkId, _search);
      await for (final option in options) {
        // The page may have been closed in the meantime.
        if (isClosed) return;
        emit(CarParkLoaded(option, isRefreshing: true));
      }
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      _isLoading = false;
    }
    if (isClosed) return;

    if (state case CarParkLoaded(:final option)) {
      emit(CarParkLoaded(option, error: error));
    } else if (error != null) {
      emit(CarParkFailed(error));
    }
  }
}
