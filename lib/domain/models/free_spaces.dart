import 'package:equatable/equatable.dart';

/// How many spaces of a car park were free at a certain time.
class const FreeSpaces(final int count, {required final DateTime measuredAt})
    extends Equatable {
  /// The source normally measures every few minutes, so an older number may be
  /// wrong.
  static const maxAge = Duration(minutes: 30);

  bool isOutdated({required DateTime now}) {
    // A time far in the future comes from a wrong clock. The phone and the
    // server may differ by a few minutes.
    return now.difference(measuredAt).abs() > maxAge;
  }

  @override
  List<Object> get props => [count, measuredAt];
}
