/// Turkey has been on UTC+3 all year round since 2016.
///
/// Dart has no built-in time zone rules, and a package would only bring a copy
/// of them that needs an app update too. If the rule changes, change it here.
const _utcOffset = Duration(hours: 3);

/// The moment when a clock in Istanbul shows this date and time, in UTC.
DateTime istanbulTimeToUtc(
  int year,
  int month,
  int day,
  int hour,
  int minute,
  int second,
) {
  return DateTime.utc(
    year,
    month,
    day,
    hour,
    minute,
    second,
  ).subtract(_utcOffset);
}

/// How long after midnight [moment] is in Istanbul.
Duration timeOfDayInIstanbul(DateTime moment) {
  final time = moment.toUtc().add(_utcOffset);
  return time.difference(DateTime.utc(time.year, time.month, time.day));
}
