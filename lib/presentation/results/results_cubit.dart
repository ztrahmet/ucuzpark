import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/presentation/errors/error_of.dart';

sealed class const ResultsState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const ResultsLoading() extends ResultsState;

final class const ResultsLoaded(
  /// The car parks that match the search, best first. There is always one.
  final List<ParkingOption> options, {

  /// Why [options] are not the latest data. Null if they are.
  final ApiException? error,
}) extends ResultsState {
  /// The time of the oldest data.
  DateTime get dataFrom => options
      .map((option) => option.dataFrom)
      .reduce((a, b) => a.isBefore(b) ? a : b);

  @override
  List<Object?> get props => [options, error];
}

final class const ResultsFailed(final ApiException error) extends ResultsState {
  @override
  List<Object?> get props => [error];
}

/// Shows the car parks for a [ParkingSearch] and keeps them up to date.
class ResultsCubit(
  final ParkingRepository _repository,
  var ParkingSearch _search,
) extends Cubit<ResultsState> {
  this : super(const ResultsLoading());

  StreamSubscription<List<ParkingOption>>? _watching;

  // The state follows from these, see _update.
  List<ParkingOption> _latest = const [];
  Set<int> _shown = const {};
  int _startedLoads = 0;
  int _runningLoads = 0;
  ApiException? _error;

  /// The user changed the search. It needs other car parks than a load that may
  /// be running.
  Future<void> change(ParkingSearch search) {
    _search = search;
    _judgeAgain();
    return _load();
  }

  /// Gets the latest data. With [refresh], free spaces are loaded again even if
  /// they are recent.
  Future<void> load({bool refresh = false}) async {
    _judgeAgain();
    // Asking again while the page is loading changes nothing. A refresh does
    // more than other requests, so it is never left out.
    if (_runningLoads == 0 || refresh) await _load(refresh: refresh);
  }

  /// Judges the known data for the current time.
  void _judgeAgain() {
    unawaited(_watching?.cancel());
    _watching = _repository.watchParking(_search).listen((options) {
      _latest = options;
      _update();
    });
  }

  Future<void> _load({bool refresh = false}) async {
    final load = ++_startedLoads;
    _runningLoads++;
    _update();
    final error = await errorOf(
      () => _repository.loadParking(_search, refresh: refresh),
    );
    _runningLoads--;
    // An older load may end after a newer one, but knows less.
    if (load == _startedLoads) _error = error;
    _update();
  }

  void _update() {
    // The page may have been closed in the meantime.
    if (isClosed) return;

    var options = _latest;
    if (_canShow(options)) {
      _shown = {for (final option in options) option.carPark.id};
    } else {
      // Those that are visible already stay, judged for the current search.
      options = [
        for (final option in options)
          if (_shown.contains(option.carPark.id)) option,
      ];
    }

    if (options.isNotEmpty) {
      emit(ResultsLoaded(options, error: _error));
    } else if (_runningLoads > 0) {
      emit(const ResultsLoading());
    } else {
      emit(ResultsFailed(_error ?? const UnexpectedResponseException()));
    }
  }

  /// Without all prices, the best car park could be the wrong one. And without
  /// a good one, a better one may still be found farther away. So the page
  /// waits, unless loading has ended and at least one price is there.
  bool _canShow(List<ParkingOption> options) {
    final hasAllPrices = options.every((option) => option.detail != null);
    if (_runningLoads > 0) {
      return hasAllPrices && options.any((option) => option.isGoodMatch);
    }
    return hasAllPrices ||
        _error == null ||
        options.any((option) => option.detail != null);
  }

  @override
  Future<void> close() async {
    await _watching?.cancel();
    await super.close();
  }
}
