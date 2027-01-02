import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/presentation/car_park/hours_bar.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

void main() {
  const red = Color(0xFFFF0000);

  /// The closed hours that the bar marks, as "from-to". It is 10 pixels wide
  /// for every hour.
  Future<Set<String>> closedHours(
    WidgetTester tester,
    String hours, {
    required int arrivalHour,
    required int stayInHours,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: AppTheme(
          colors: AppColors.light,
          child: Center(
            child: SizedBox(
              width: 240,
              child: HoursBar(
                hours: OpeningHours.tryParse(hours)!,
                // Istanbul is 3 hours ahead.
                arrival: DateTime.utc(2026, 6, 15, arrivalHour - 3),
                stay: Duration(hours: stayInHours),
                closedColor: red,
              ),
            ),
          ),
        ),
      ),
    );
    final marked = <String>{};
    expect(
      find.byType(CustomPaint),
      paints..everything((method, arguments) {
        if (method == #drawRRect && (arguments[1] as Paint).color == red) {
          final part = arguments[0] as RRect;
          marked.add('${part.left ~/ 10}-${part.right ~/ 10}');
        }
        return true;
      }),
    );
    return marked;
  }

  testWidgets('HoursBar marks when it is closed during the visit', (
    tester,
  ) async {
    // Over night, until it opens again.
    expect(
      await closedHours(
        tester,
        '08:00-23:00',
        arrivalHour: 22,
        stayInHours: 12,
      ),
      {'23-24', '0-8'},
    );
    // Only until the user leaves.
    expect(
      await closedHours(tester, '08:00-18:00', arrivalHour: 16, stayInHours: 4),
      {'18-20'},
    );
    // Closed on arrival.
    expect(
      await closedHours(tester, '10:00-18:00', arrivalHour: 7, stayInHours: 5),
      {'7-10'},
    );
  });
}
