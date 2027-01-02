import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';

void main() {
  final time = DateTime.utc(2026, 8, 6, 9);

  bool isOutdatedAfter(Duration age) {
    return FreeSpaces(3, measuredAt: time).isOutdated(now: time.add(age));
  }

  test('FreeSpaces are outdated after 30 minutes', () {
    expect(isOutdatedAfter(const Duration(minutes: 30)), isFalse);
    expect(isOutdatedAfter(const Duration(minutes: 30, seconds: 1)), isTrue);
    // The clocks of the phone and the server differ a bit, but not much.
    expect(isOutdatedAfter(const Duration(minutes: -5)), isFalse);
    expect(isOutdatedAfter(const Duration(hours: -1)), isTrue);
  });
}
