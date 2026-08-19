import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/app/app_theme.dart';

void main() {
  /// Android shows its own colors until the app has started.
  Color androidColor(String folder, String name) {
    final colors = File(
      'android/app/src/main/res/$folder/colors.xml',
    ).readAsStringSync();
    final hex = RegExp('name="$name">#([0-9a-f]{6})<').firstMatch(colors)![1]!;
    return Color(int.parse('ff$hex', radix: 16));
  }

  test('the start screen has the background color of the app', () {
    expect(
      androidColor('values', 'surface'),
      AppTheme.light.colorScheme.surface,
    );
    expect(
      androidColor('values-night', 'surface'),
      AppTheme.dark.colorScheme.surface,
    );
  });

  test('the icon has the main color of the app', () {
    final color = androidColor('values', 'icon_background');

    expect(color, AppTheme.light.colorScheme.primary);
    expect(File('design/icon.svg').readAsStringSync(), contains('#00696d'));
  });
}
