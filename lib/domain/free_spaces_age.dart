/// Free spaces normally change every 5 minutes, so older ones may be wrong.
const _maxAge = Duration(minutes: 30);

/// Whether free spaces measured at [time] are unknown or too old to rely on.
bool isTooOldForFreeSpaces(DateTime? time, {required DateTime now}) {
  // A time far in the future comes from a wrong clock. The phone and the server
  // may differ by a few minutes.
  return time == null || now.difference(time).abs() > _maxAge;
}
