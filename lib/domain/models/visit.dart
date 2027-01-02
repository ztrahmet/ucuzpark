import 'package:equatable/equatable.dart';

/// When the user parks, and for how long.
class const Visit({
  required final Duration stay,

  /// Null for arriving now.
  final DateTime? arrival,
}) extends Equatable {
  /// The stays to choose from, up to a day. Prices change after full hours, or
  /// when free minutes end.
  static final List<Duration> stays = List.unmodifiable([
    for (var minutes = 15; minutes <= Duration.minutesPerDay; minutes += 15)
      Duration(minutes: minutes),
  ]);

  /// The ones that a user can have as the usual stay.
  static const usualStays = [
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(hours: 1),
    Duration(hours: 2),
    Duration(hours: 3),
    Duration(hours: 4),
    Duration(hours: 6),
    Duration(hours: 8),
    Duration(hours: 12),
    Duration(hours: 24),
  ];

  /// Whether the arrival is still to come. A planned time that has passed
  /// counts as arriving now.
  bool isLater(DateTime now) => arrival?.isAfter(now) ?? false;

  /// When the user arrives if it is [now].
  DateTime arrivalAt(DateTime now) => isLater(now) ? arrival! : now;

  @override
  List<Object?> get props => [arrival, stay];
}
