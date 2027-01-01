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

/// What a clock in Istanbul shows at [moment]. Only for showing it to people.
DateTime toIstanbulClock(DateTime moment) => moment.toUtc().add(_utcOffset);

/// The next moment when a clock in Istanbul shows this [timeOfDay]. The current
/// minute counts too.
DateTime nextTimeInIstanbul(Duration timeOfDay, {required DateTime now}) {
  final sinceMidnight = timeOfDayInIstanbul(now);
  final midnight = now.toUtc().subtract(sinceMidnight);
  final isOver = timeOfDay.inMinutes < sinceMidnight.inMinutes;
  return midnight.add(timeOfDay + Duration(days: isOver ? 1 : 0));
}

/// How long after midnight [moment] is in Istanbul.
Duration timeOfDayInIstanbul(DateTime moment) {
  final time = toIstanbulClock(moment);
  return time.difference(DateTime.utc(time.year, time.month, time.day));
}
