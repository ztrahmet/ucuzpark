import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/free_spaces_age.dart';

void main() {
  test('free spaces are outdated after 30 minutes or without a time', () {
    final time = DateTime.utc(2026, 8, 6, 9);
    bool isOutdatedAfter(Duration age) {
      return isTooOldForFreeSpaces(time, now: time.add(age));
    }

    expect(isOutdatedAfter(Duration.zero), isFalse);
    expect(isOutdatedAfter(const Duration(minutes: 30)), isFalse);
    expect(isOutdatedAfter(const Duration(minutes: 30, seconds: 1)), isTrue);
    expect(isTooOldForFreeSpaces(null, now: time), isTrue);
  });

  test('a time far in the future is wrong, a few minutes are not', () {
    final now = DateTime.utc(2026, 8, 6, 9);
    bool isTooOld(Duration ahead) {
      return isTooOldForFreeSpaces(now.add(ahead), now: now);
    }

    expect(isTooOld(const Duration(minutes: 5)), isFalse);
    expect(isTooOld(const Duration(hours: 1)), isTrue);
  });
}
