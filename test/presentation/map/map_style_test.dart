import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_native_ffi/maplibre_native_ffi.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/map/map_style.dart';

import '../../helpers/map_engine.dart';

void main() {
  Map<String, dynamic> styleFor(AppColors colors) =>
      jsonDecode(mapStyle(colors.brightness)) as Map<String, dynamic>;

  List<Map<String, dynamic>> layersOf(Map<String, dynamic> style) =>
      (style['layers'] as List).cast();

  test('the map has the color of the app', () {
    for (final colors in AppColors.values) {
      final hex = colors.map.toARGB32().toRadixString(16).substring(2);
      expect(layersOf(styleFor(colors)).first['paint'], {
        'background-color': '#$hex',
      });
    }
  });

  test('the engine of the map understands the whole style', () async {
    final complaints = <String>[];
    setLogCallback(
      handler: LogHandler(
        callback: (_, _, _, message) => complaints.add(message),
      ),
    );
    addTearDown(setLogCallback);
    final map = await startMapEngine();

    Future<void> show(Map<String, dynamic> style) {
      // Nothing may be loaded from the internet.
      style['sources'] = {
        for (final name in (style['sources'] as Map<String, dynamic>).keys)
          name: {'type': 'vector', 'tiles': <String>[]},
      };
      return map.setStyle(JsonDocument.text(style));
    }

    for (final colors in AppColors.values) {
      await show(styleFor(colors));
    }
    // A mistake at the end shows that the engine does complain, and that
    // everything before has been said by then.
    final broken = styleFor(AppColors.light);
    layersOf(broken).last['type'] = 'mistake';
    await show(broken);
    while (complaints.isEmpty) {
      await pumpEventQueue();
    }
    expect(complaints, [contains('mistake')]);
  });
}
