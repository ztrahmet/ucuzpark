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

/// How long after midnight [moment] is in Istanbul.
Duration timeOfDayInIstanbul(DateTime moment) {
  final time = toIstanbulClock(moment);
  return time.difference(DateTime.utc(time.year, time.month, time.day));
}

/// How many days after [now] the date of [moment] is in Istanbul.
int daysUntil(DateTime moment, {required DateTime now}) {
  return (moment.difference(now) + timeOfDayInIstanbul(now)).inDays;
}

/// The next full quarters of an hour within a day, in UTC.
List<DateTime> nextQuarters({required DateTime now}) {
  const quarter = Duration(minutes: 15);
  final sinceLast = Duration(
    microseconds: now.microsecondsSinceEpoch % quarter.inMicroseconds,
  );
  final first = now.toUtc().subtract(sinceLast).add(quarter);
  return [
    for (var i = 0; i < Duration.minutesPerDay ~/ quarter.inMinutes; i++)
      first.add(quarter * i),
  ];
}
