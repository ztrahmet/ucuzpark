import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/ispark/car_park_parser.dart';
import 'package:ucuzpark/domain/opening_hours.dart';

import '../helpers/fixtures.dart';

void main() {
  OpeningHours hours(int opensAt, int openFor) {
    return OpeningHours(
      opensAt: Duration(hours: opensAt),
      openFor: Duration(hours: openFor),
    );
  }

  /// The status for an arrival at an Istanbul time such as "22:30".
  OpeningStatus status(String workHours, String arrival, Duration stay) {
    return OpeningHours.tryParse(workHours)!.statusFor(
      arrival: DateTime.parse('2026-06-15T$arrival+03:00'),
      stay: stay,
    );
  }

  const open = OpeningStatus.open;
  const closesDuringStay = OpeningStatus.closesDuringStay;
  const closedInBetween = OpeningStatus.closedInBetween;
  const closed = OpeningStatus.closed;

  group('OpeningHours.tryParse', () {
    test('reads all opening hours in the real list', () {
      final unreadable = parseCarParks(readFixture('ispark/list'))
          .map((listed) => listed.carPark.workHours)
          .where((workHours) => OpeningHours.tryParse(workHours) == null);

      expect(unreadable, isEmpty);
    });

    final examples = {
      '24 Saat': OpeningHours.allDay,
      '08:00-23:00': hours(8, 15),
      '08:00-00:00': hours(8, 16),
      '08:00-24:00': hours(8, 16),
      '13:00-07:00': hours(13, 18),
      '00:00-00:00': OpeningHours.allDay,
      ' 8:00 - 23:00 ': hours(8, 15),
    };
    test('reads what the source could write', () {
      expect({
        for (final text in examples.keys) text: OpeningHours.tryParse(text),
      }, examples);
    });

    test('reads nothing else', () {
      const others = ['', 'Kapalı', '08:00', '08:00-25:00', '08:60-10:00'];
      expect(others.map(OpeningHours.tryParse), everyElement(isNull));
    });
  });

  test('OpeningHours.closesAt may be on the next day', () {
    Duration? closesAt(String text) => OpeningHours.tryParse(text)?.closesAt;

    expect(closesAt('08:00-23:30'), const Duration(hours: 23, minutes: 30));
    expect(closesAt('13:00-07:00'), const Duration(hours: 7));
    expect(closesAt('08:00-00:00'), Duration.zero);
  });

  group('OpeningHours.statusFor', () {
    const hour = Duration(hours: 1);

    final examples = [
      ('24 Saat', '03:00', hour * 24, open),
      // Within one day.
      ('08:00-23:00', '07:59', hour, closed),
      ('08:00-23:00', '08:00', hour, open),
      ('08:00-23:00', '20:00', hour * 3, open),
      ('08:00-23:00', '20:01', hour * 3, closesDuringStay),
      // Open again when the stay ends.
      ('08:00-23:00', '18:00', hour * 20, closedInBetween),
      ('08:00-23:00', '08:00', hour * 24, closedInBetween),
      ('08:00-23:00', '20:00', hour * 12, closedInBetween),
      ('08:00-23:00', '20:00', hour * 11.99, closesDuringStay),
      ('13:00-07:00', '02:00', hour * 11, closedInBetween),
      ('08:00-23:00', '23:00', hour, closed),
      // Until midnight.
      ('08:00-00:00', '23:30', hour ~/ 2, open),
      ('08:00-00:00', '23:30', hour, closesDuringStay),
      ('08:00-00:00', '00:00', hour, closed),
      // Past midnight.
      ('13:00-07:00', '23:00', hour * 8, open),
      ('13:00-07:00', '02:00', hour * 5, open),
      ('13:00-07:00', '02:00', hour * 6, closesDuringStay),
      ('13:00-07:00', '07:00', hour, closed),
      ('13:00-07:00', '12:59', hour, closed),
    ];
    test('knows whether it is open on arriving and on leaving', () {
      expect(
        [for (final (hours, at, stay, _) in examples) status(hours, at, stay)],
        [for (final (_, _, _, expected) in examples) expected],
      );
    });

    test('knows how long it is open after leaving', () {
      Duration? left(String arrival, Duration stay) =>
          OpeningHours.tryParse('08:00-23:00')!.openAfterLeaving(
            arrival: DateTime.parse('2026-06-15T$arrival+03:00'),
            stay: stay,
          );

      expect(left('20:00', hour * 2), hour);
      expect(left('20:00', hour * 3), Duration.zero);
      expect(left('20:00', hour * 4), isNull);
      // The next day.
      expect(left('23:00', hour), isNull);
      expect(left('22:30', hour * 24), hour ~/ 2);
    });

    test('does not depend on the time zone of the arrival time', () {
      final hours = OpeningHours.tryParse('08:00-23:00')!;
      // 23:30 in Istanbul.
      final arrival = DateTime.utc(2026, 6, 15, 20, 30);

      expect(hours.statusFor(arrival: arrival, stay: hour), closed);
      expect(hours.statusFor(arrival: arrival.toLocal(), stay: hour), closed);
    });
  });
}
