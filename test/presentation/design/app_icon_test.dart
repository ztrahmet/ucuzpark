import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';

void main() {
  test('reads lines and curves', () {
    expect(parseSvgPath('M5 19L19 5').getBounds(), _box(5, 5, 19, 19));
    expect(parseSvgPath('M5 19l14-14').getBounds(), _box(5, 5, 19, 19));
    expect(parseSvgPath('M6 11h12v9H6z').getBounds(), _box(6, 11, 18, 20));
    final circle = parseSvgPath('M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16z');
    expect(circle.getBounds().center, offsetMoreOrLessEquals(_center));
    expect(circle.contains(const Offset(5, 12)), isTrue);
    expect(circle.contains(const Offset(19, 12)), isTrue);
  });

  test('every icon fills its square, and stays inside', () {
    for (final icon in AppIcons.values) {
      final bounds = icon.path.getBounds();
      expect(
        _box(1, 1, 23, 23).expandToInclude(bounds),
        _box(1, 1, 23, 23),
        reason: icon.name,
      );
      expect(bounds.longestSide, greaterThanOrEqualTo(10), reason: icon.name);
    }
  });
}

const _center = Offset(12, 12);

Rect _box(double left, double top, double right, double bottom) {
  return Rect.fromLTRB(left, top, right, bottom);
}
