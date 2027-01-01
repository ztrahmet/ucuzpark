import 'package:equatable/equatable.dart';

/// When the user parks, and for how long.
class Visit extends Equatable {
  const Visit({required this.stay, this.arrival});

  /// The stays to choose from. Prices nearly always change after 1, 2, 4, 8 and
  /// 12 hours, and many car parks are free for 15 minutes.
  static const stays = [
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
