import 'package:equatable/equatable.dart';

/// When the user parks, and for how long.
class Visit extends Equatable {
  const Visit({required this.stay, this.arrival});

  /// The stays to choose from: 30 minutes to 24 hours. The steps get bigger,
  /// because long price ranges do too.
  static const stays = [
    Duration(minutes: 30),
    Duration(hours: 1),
    Duration(minutes: 90),
    Duration(hours: 2),
    Duration(minutes: 150),
    Duration(hours: 3),
    Duration(hours: 4),
    Duration(hours: 5),
    Duration(hours: 6),
    Duration(hours: 7),
    Duration(hours: 8),
    Duration(hours: 9),
    Duration(hours: 10),
    Duration(hours: 11),
    Duration(hours: 12),
    Duration(hours: 15),
    Duration(hours: 18),
    Duration(hours: 21),
    Duration(hours: 24),
  ];

  /// Null for arriving now.
  final DateTime? arrival;

  final Duration stay;

  /// Whether the arrival is still to come. A planned time that has passed
  /// counts as arriving now.
  bool isLater(DateTime now) => arrival?.isAfter(now) ?? false;

  /// When the user arrives if it is [now].
  DateTime arrivalAt(DateTime now) => isLater(now) ? arrival! : now;

  @override
  List<Object?> get props => [arrival, stay];
}
