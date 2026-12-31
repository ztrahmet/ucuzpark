import 'package:bloc_concurrency/bloc_concurrency.dart';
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
    // Asking again while the page is loading changes nothing.
    on<ResultsRequested>(_onRequested, transformer: droppable());
    on<ResultsUnavailableToggled>(_onUnavailableToggled);
  }

  final ParkingRepository _repository;
  final ParkingSearch _search;

  Future<void> _onRequested(
    ResultsRequested event,
    Emitter<ResultsState> emit,
  ) async {
    switch (state) {
      case ResultsLoaded(:final options, :final error) when event.refresh:
        emit(_loaded(options, isRefreshing: true, error: error));
      case ResultsFailed():
        emit(const ResultsLoading());
      case ResultsLoading() || ResultsLoaded():
        break;
    }

    ApiException? error;
    try {
      await emit.onEach(
        _repository.findParking(_search, refresh: event.refresh),
        onData: (options) => emit(_loaded(options, isRefreshing: true)),
      );
    } on ApiException catch (exception) {
      error = exception;
    }

    if (state case ResultsLoaded(:final options)) {
      emit(_loaded(options, error: error));
    } else if (error != null) {
      emit(ResultsFailed(error));
    }
  }

  void _onUnavailableToggled(
    ResultsUnavailableToggled event,
    Emitter<ResultsState> emit,
  ) {
    if (state case ResultsLoaded(
      :final options,
      :final isRefreshing,
      :final error,
    )) {
      emit(
        ResultsLoaded(
          options,
          showUnavailable: event.show,
          isRefreshing: isRefreshing,
          error: error,
        ),
      );
    }
  }

  /// Keeps the switch for full and closed car parks as the user set it.
  ResultsLoaded _loaded(
    List<ParkingOption> options, {
    bool isRefreshing = false,
    ApiException? error,
  }) {
    return ResultsLoaded(
      options,
      showUnavailable: switch (state) {
        ResultsLoaded(:final showUnavailable) => showUnavailable,
        ResultsLoading() || ResultsFailed() => false,
      },
      isRefreshing: isRefreshing,
      error: error,
    );
  }
}
