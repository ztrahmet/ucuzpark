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
}
