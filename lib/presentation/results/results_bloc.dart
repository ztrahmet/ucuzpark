import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_results.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

part 'results_event.dart';
part 'results_state.dart';

/// Loads the car parks for one [ParkingSearch].
class ResultsBloc extends Bloc<ResultsEvent, ResultsState> {
  ResultsBloc(this._repository, this._search) : super(const ResultsLoading()) {
    on<ResultsRequested>(_onRequested);
    // Pulling again while a refresh is running changes nothing.
    on<ResultsRefreshed>(_onRefreshed, transformer: droppable());
    on<ResultsUnavailableToggled>(_onUnavailableToggled);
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

  Future<void> _onRefreshed(
    ResultsRefreshed event,
    Emitter<ResultsState> emit,
  ) async {
    if (state case ResultsLoaded(:final results, :final showUnavailable)) {
      emit(
        ResultsLoaded(
          results,
          showUnavailable: showUnavailable,
          isRefreshing: true,
        ),
      );

      ParkingResults newResults;
      try {
        newResults = await _repository.findParking(
          _search,
          refresh: !event.isAutomatic,
        );
      } on ApiException catch (error) {
        newResults = results.withError(error);
      }

      // The user may have used the switch while this was loading.
      if (state case ResultsLoaded(:final showUnavailable)) {
        emit(ResultsLoaded(newResults, showUnavailable: showUnavailable));
      }
    }
  }

  void _onUnavailableToggled(
    ResultsUnavailableToggled event,
    Emitter<ResultsState> emit,
  ) {
    if (state case ResultsLoaded(:final results, :final isRefreshing)) {
      emit(
        ResultsLoaded(
          results,
          showUnavailable: event.show,
          isRefreshing: isRefreshing,
        ),
      );
    }
  }
}
