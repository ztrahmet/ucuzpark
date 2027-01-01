import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/models/visit.dart';

void main() {
  final now = DateTime.utc(2026, 6, 15, 9);
  const stay = Duration(hours: 1);

  group('Visit.arrivalAt', () {
    test('is now without a planned time', () {
      expect(const Visit(stay: stay).arrivalAt(now), now);
    });

    test('is the planned time until it has passed', () {
      final later = now.add(const Duration(minutes: 1));
      final visit = Visit(stay: stay, arrival: later);

      expect(visit.arrivalAt(now), later);
      final afterwards = now.add(const Duration(minutes: 2));
      expect(visit.arrivalAt(afterwards), afterwards);
    });
  });
}
