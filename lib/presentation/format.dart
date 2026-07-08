import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';

/// Turns values into texts in the current language.
extension Format on AppLocalizations {
  String duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % Duration.minutesPerHour;

    if (hours == 0) return durationMinutes(minutes);
    if (minutes == 0) return durationHours(hours);
    return durationHoursMinutes(hours, minutes);
  }

  /// Rounds to 10 m, or to 0.1 km from 1 km on.
  String distance(num meters) {
    final rounded = (meters / 10).round() * 10;
    if (rounded < 1000) return distanceMeters(rounded);
    return distanceKilometers((meters / 100).round() / 10);
  }

  String destinationName(Destination destination) => switch (destination) {
    Place(:final name) => name,
    CurrentLocation() => destinationCurrentLocation,
  };
}
