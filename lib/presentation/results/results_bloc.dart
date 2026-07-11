import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

part 'results_event.dart';
part 'results_state.dart';

/// Loads the car parks for one [ParkingSearch].
class ResultsBloc extends Bloc<ResultsEvent, ResultsState> {
  ResultsBloc(this._repository, this._search) : super(const ResultsLoading()) {
    on<ResultsRequested>(_onRequested);
  }

  final ParkingRepository _repository;
  final ParkingSearch _search;

  Future<void> _onRequested(
    ResultsRequested event,
    Emitter<ResultsState> emit,
  ) async {
    emit(const ResultsLoading());
    try {
      emit(ResultsLoaded(await _repository.findParking(_search)));
    } on ApiException catch (error) {
      emit(ResultsFailed(error));
    }
  }
}
