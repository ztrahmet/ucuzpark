enum LocationProblem {
  /// Location is turned off for the whole phone.
  turnedOff,

  /// The user did not allow it this time.
  denied,

  /// The phone does not ask again. Only the settings can change this.
  deniedForever,

  /// Allowed, but the phone could not find its position.
  notFound,
}

/// Why the position of the phone is not available.
class LocationException implements Exception {
  const LocationException(this.problem);

  final LocationProblem problem;
}
