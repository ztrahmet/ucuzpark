import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

void main() {
  /// Android shows its own colors until the app has started.
  Color androidColor(String folder, String name) {
    final colors = File('android/app/src/main/res/$folder/colors.xml')
        .readAsStringSync();
    final hex = RegExp('name="$name">#([0-9a-f]{6})<').firstMatch(colors)![1]!;
    return Color(int.parse('ff$hex', radix: 16));
  }

  test('the start screen has the color of the map', () {
    expect(androidColor('values', 'surface'), AppColors.light.map);
    expect(androidColor('values-night', 'surface'), AppColors.dark.map);
  });

  test('the icon has the main color of the app', () {
    expect(androidColor('values', 'icon_background'), AppColors.light.accent);
  });
}
