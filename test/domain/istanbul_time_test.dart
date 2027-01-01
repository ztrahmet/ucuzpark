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

  test('finds the next moment for a time of day in Istanbul', () {
    // 01:30:20 on June 15 in Istanbul, which is still June 14 in UTC.
    final now = DateTime.utc(2026, 6, 14, 22, 30, 20);
    DateTime next(int hour, int minute) => nextTimeInIstanbul(
      Duration(hours: hour, minutes: minute),
      now: now.toLocal(),
    );

    expect(next(1, 31), DateTime.utc(2026, 6, 14, 22, 31));
    expect(next(23, 0), DateTime.utc(2026, 6, 15, 20));
    expect(next(1, 29), DateTime.utc(2026, 6, 15, 22, 29));
    // The current minute is now, not tomorrow.
    expect(next(1, 30), DateTime.utc(2026, 6, 14, 22, 30));
  });

  test('knows the time of day in Istanbul, whatever zone the time is in', () {
    final moment = DateTime.utc(2026, 6, 14, 22, 30);
    const expected = Duration(hours: 1, minutes: 30);

    expect(timeOfDayInIstanbul(moment), expected);
    expect(timeOfDayInIstanbul(moment.toLocal()), expected);
  });
}
