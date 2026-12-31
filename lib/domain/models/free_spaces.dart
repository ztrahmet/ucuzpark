import 'package:equatable/equatable.dart';

/// How many spaces of a car park were free at a certain time.
class FreeSpaces extends Equatable {
  const FreeSpaces(this.count, {required this.measuredAt});

  /// The source normally measures every few minutes, so an older number may be
  /// wrong.
  static const _maxAge = Duration(minutes: 30);

  final int count;
  final DateTime measuredAt;

  bool isOutdated({required DateTime now}) {
    // A time far in the future comes from a wrong clock. The phone and the
    // server may differ by a few minutes.
    return now.difference(measuredAt).abs() > _maxAge;
  }

  @override
  List<Object> get props => [count, measuredAt];
}
