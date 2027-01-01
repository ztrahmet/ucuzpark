import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';

part 'results_event.dart';
part 'results_state.dart';

/// Shows the car parks for a [ParkingSearch] and keeps them up to date.
class ResultsBloc extends Bloc<ResultsEvent, ResultsState> {
  ResultsBloc(this._repository, this._search) : super(const ResultsLoading()) {
    on<ResultsRequested>(_onRequested);
    // Watching again judges the same data for the current time.
    on<_ResultsWatched>(_onWatched, transformer: restartable());
    on<ResultsSearchChanged>(_onSearchChanged);
    on<ResultsUnavailableToggled>(_onUnavailableToggled);
  }

  final ParkingRepository _repository;
  ParkingSearch _search;

  // The state follows from these, see _update.
  List<ParkingOption>? _latest;
  List<ParkingOption>? _shown;
  int _startedLoads = 0;
  int _runningLoads = 0;
  ApiException? _error;
  bool _showUnavailable = false;

  Future<void> _onRequested(
    ResultsRequested event,
    Emitter<ResultsState> emit,
  ) async {
    add(const _ResultsWatched());
    // Asking again while the page is loading changes nothing. A refresh does
    // more than other requests, so it is never left out.
    if (_runningLoads > 0 && !event.refresh) return;
    await _load(emit, refresh: event.refresh);
  }

  Future<void> _onSearchChanged(
    ResultsSearchChanged event,
    Emitter<ResultsState> emit,
  ) async {
    _search = event.search;
    add(const _ResultsWatched());
    // This needs other car parks than a load that may be running.
    await _load(emit);
  }

  Future<void> _load(Emitter<ResultsState> emit, {bool refresh = false}) async {
    final load = ++_startedLoads;
    _runningLoads++;
    _update(emit);
    // Stays if anything but an ApiException is thrown. That is a mistake in the
    // app, but the page must not load forever.
    ApiException? error = const UnexpectedResponseException();
    try {
      await _repository.loadParking(_search, refresh: refresh);
      error = null;
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      _runningLoads--;
      // An older load may end after a newer one, but knows less.
      if (load == _startedLoads) _error = error;
      _update(emit);
    }
  }

  Future<void> _onWatched(_ResultsWatched event, Emitter<ResultsState> emit) {
    return emit.onEach(
      _repository.watchParking(_search),
      onData: (options) {
        _latest = options;
        _update(emit);
      },
    );
  }

  void _onUnavailableToggled(
    ResultsUnavailableToggled event,
    Emitter<ResultsState> emit,
  ) {
    _showUnavailable = event.show;
    _update(emit);
  }

  void _update(Emitter<ResultsState> emit) {
    final isLoading = _runningLoads > 0;
    if (_latest case final latest? when _canShow(latest)) _shown = latest;

    if (_shown case final options?) {
      emit(
        ResultsLoaded(
          options,
          showUnavailable: _showUnavailable,
          isRefreshing: isLoading,
          error: _error,
        ),
      );
    } else if (isLoading) {
      emit(const ResultsLoading());
    } else {
      emit(ResultsFailed(_error ?? const UnexpectedResponseException()));
    }
  }

  /// Without all prices, the best car park could be the wrong one. So the page
  /// waits for them, unless loading has ended and at least one is there.
  bool _canShow(List<ParkingOption> options) {
    if (options.every((option) => option.detail != null)) return true;
    if (_runningLoads > 0) return false;
    return _error == null || options.any((option) => option.detail != null);
  }
}
