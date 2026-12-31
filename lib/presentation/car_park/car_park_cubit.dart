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
    this.error,
  });

  /// The latest data there is. Starts with what the results page knew.
  final ParkingOption option;

  final bool isLoading;

  /// Why the latest data could not be loaded.
  final ApiException? error;

  @override
  List<Object?> get props => [option, isLoading, error];
}

/// Shows one car park right away and loads its latest data.
class CarParkCubit extends Cubit<CarParkState> {
  CarParkCubit(
    this._repository, {
    required ParkingOption option,
    required this._search,
  }) : super(CarParkState(option: option));

  final ParkingRepository _repository;
  final ParkingSearch _search;

  Future<void> load() async {
    if (state.isLoading) return;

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

    emit(CarParkState(option: option, error: error));
  }
}
