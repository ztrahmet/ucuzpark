import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/visit.dart';

void main() {
  final now = DateTime.utc(2026, 6, 15, 9);
  const stay = Duration(hours: 1);

  test('Visit.arrivalAt is the planned time until that has passed', () {
    final later = now.add(const Duration(minutes: 1));
    final afterwards = now.add(const Duration(minutes: 2));
    final planned = Visit(stay: stay, arrival: later);

    expect(planned.arrivalAt(now), later);
    expect(planned.arrivalAt(afterwards), afterwards);
    expect(const Visit(stay: stay).arrivalAt(now), now);
  });

  test('the usual stays get longer step by step, and can all be chosen', () {
    for (var i = 1; i < Visit.usualStays.length; i++) {
      expect(Visit.usualStays[i], greaterThan(Visit.usualStays[i - 1]));
    }
    expect(Visit.stays, containsAll(Visit.usualStays));
  });
}
