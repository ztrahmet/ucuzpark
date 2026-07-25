import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

class CarParkState extends Equatable {
  const CarParkState({
    required this.option,
    this.isLoading = false,
    this.areFreeSpacesOutdated = false,
    this.error,
  });

  /// The latest data there is. Starts with what the results page knew.
  final ParkingOption option;

  final bool isLoading;

  /// Whether to warn that the number of free spaces may be wrong.
  final bool areFreeSpacesOutdated;

  /// Why the latest data could not be loaded.
  final ApiException? error;

  @override
  List<Object?> get props => [option, isLoading, areFreeSpacesOutdated, error];
}

/// Shows one car park right away and loads its latest data.
class CarParkCubit extends Cubit<CarParkState> {
  CarParkCubit(
    this._repository, {
    required ParkingOption option,
    required this._search,
    this._now = DateTime.now,
  }) : super(CarParkState(option: option));

  final ParkingRepository _repository;
  final ParkingSearch _search;
  final DateTime Function() _now;

  Future<void> load() async {
    emit(CarParkState(option: state.option, isLoading: true));

    var option = state.option;
    ApiException? error;
    try {
      option = await _repository.refreshOption(option, _search);
    } on ApiException catch (exception) {
      error = exception;
    }
    // The page may have been closed in the meantime.
    if (isClosed) return;

    emit(
      CarParkState(
        option: option,
        areFreeSpacesOutdated:
            option.detail?.areFreeSpacesOutdated(_now()) ?? true,
        error: error,
      ),
    );
  }
}
