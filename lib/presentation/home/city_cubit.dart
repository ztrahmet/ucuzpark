import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/presentation/errors/error_of.dart';

class const CityState({
  /// All car parks of the city. Empty until they are known.
  final List<ParkingOption> options = const [],

  /// Why [options] are not the latest data. Null if they are.
  final ApiException? error,
}) extends Equatable {
  /// When the list of car parks was loaded. Null before the first time. Some of
  /// them may be older, if their service did not answer.
  DateTime? get listedAt => options.isEmpty
      ? null
      : options
            .map((option) => option.known.listedAt)
            .reduce((a, b) => a.isAfter(b) ? a : b);

  @override
  List<Object?> get props => [options, error];
}

/// Shows all car parks of the city, for somebody who arrives now.
class CityCubit(final ParkingRepository _repository) extends Cubit<CityState> {
  this : super(const CityState());

  StreamSubscription<List<ParkingOption>>? _watching;

  Future<void> load({bool refresh = false}) async {
    unawaited(_watching?.cancel());
    _watching = _repository
        .watchCity(const Visit(stay: Duration(hours: 1)))
        .listen(
          (options) => emit(CityState(options: options, error: state.error)),
        );

    final error = await errorOf(() => _repository.loadCity(refresh: refresh));
    if (!isClosed) emit(CityState(options: state.options, error: error));
  }

  @override
  Future<void> close() async {
    await _watching?.cancel();
    await super.close();
  }
}
