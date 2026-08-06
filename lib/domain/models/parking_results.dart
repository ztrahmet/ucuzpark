import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';

/// The answer to a search.
class ParkingResults extends Equatable {
  const ParkingResults({
    required this.options,
    required this.loadedAt,
    this.error,
  });

  /// All car parks within the radius, best first.
  final List<ParkingOption> options;

  /// When the list of car parks was loaded.
  final DateTime loadedAt;

  /// Why the latest data could not be loaded. [options] come from saved data
  /// then.
  final ApiException? error;

  ParkingResults withError(ApiException error) {
    return ParkingResults(options: options, loadedAt: loadedAt, error: error);
  }

  @override
  List<Object?> get props => [options, loadedAt, error];
}
