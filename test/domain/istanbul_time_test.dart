import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';

void main() {
  test('converts Istanbul time to UTC in summer and winter', () {
    expect(
      istanbulTimeToUtc(2026, 6, 15, 1, 30, 0),
      DateTime.utc(2026, 6, 14, 22, 30),
    );
    expect(
      istanbulTimeToUtc(2026, 1, 1, 12, 0, 5),
      DateTime.utc(2026, 1, 1, 9, 0, 5),
    );
  });

  test('knows the time of day in Istanbul, whatever zone the time is in', () {
    final moment = DateTime.utc(2026, 6, 14, 22, 30);
    const expected = Duration(hours: 1, minutes: 30);

    expect(timeOfDayInIstanbul(moment), expected);
    expect(timeOfDayInIstanbul(moment.toLocal()), expected);
  });

  test('counts the days until a date in Istanbul', () {
    // 23:30 on June 15 in Istanbul.
    final now = DateTime.utc(2026, 6, 15, 20, 30);

    int days(DateTime moment) => daysUntil(moment, now: now);
    expect(days(DateTime.utc(2026, 6, 15, 20, 59)), 0);
    expect(days(DateTime.utc(2026, 6, 15, 21)), 1);
    expect(days(DateTime.utc(2026, 6, 16, 20, 59)), 1);
    expect(days(DateTime.utc(2026, 6, 16, 21)), 2);
  });

  test('knows the quarters of an hour within a day', () {
    final quarters = nextQuarters(now: DateTime.utc(2026, 6, 15, 9, 7, 30));

    expect(quarters.first, DateTime.utc(2026, 6, 15, 9, 15));
    expect(quarters[1], DateTime.utc(2026, 6, 15, 9, 30));
    expect(quarters.last, DateTime.utc(2026, 6, 16, 9));
  });
}
