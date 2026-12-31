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
    on<ResultsUnavailableToggled>(_onUnavailableToggled);
  }

  final ParkingRepository _repository;
  final ParkingSearch _search;

  bool _isLoading = false;

  /// Whether the user asked for a refresh while the page was loading.
  bool _mustRefresh = false;

  Future<void> _onRequested(
    ResultsRequested event,
    Emitter<ResultsState> emit,
  ) async {
    if (_isLoading) {
      // Asking again changes nothing, but a refresh must not get lost.
      _mustRefresh |= event.refresh;
      return;
    }
    _isLoading = true;

    switch (state) {
      case ResultsLoaded(:final options, :final error) when event.refresh:
        emit(_loaded(options, isRefreshing: true, error: error));
      case ResultsFailed():
        emit(const ResultsLoading());
      case ResultsLoading() || ResultsLoaded():
        break;
    }

    // Stays if anything but an ApiException is thrown. That is a mistake in the
    // app, but the page must not load forever.
    ApiException? error = const UnexpectedResponseException();
    try {
      await emit.onEach(
        _repository.findParking(_search, refresh: event.refresh),
        onData: (options) => emit(_loaded(options, isRefreshing: true)),
      );
      error = null;
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      _isLoading = false;
      if (state case ResultsLoaded(:final options)) {
        emit(_loaded(options, isRefreshing: _mustRefresh, error: error));
      } else if (error != null) {
        emit(ResultsFailed(error));
      }
      if (_mustRefresh && !emit.isDone) {
        _mustRefresh = false;
        add(const ResultsRequested(refresh: true));
      }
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
