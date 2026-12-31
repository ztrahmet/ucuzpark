import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/l10n/l10n.dart';

void main() {
  final languages = [
    for (final locale in AppLocalizations.supportedLocales) locale.languageCode,
  ];

  Set<String> textKeys(String language) {
    final file = File('lib/l10n/app_$language.arb');
    final arb = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return arb.keys.where((key) => !key.startsWith('@')).toSet();
  }

  test('Turkish is the fallback language', () {
    expect(languages.first, 'tr');
  });

  for (final language in languages.where((code) => code != 'en')) {
    test('$language has exactly the same texts as English', () {
      expect(textKeys(language), textKeys('en'));
    });
  }

  test('the Android language setting offers every app language', () {
    final config = File('android/app/src/main/res/xml/locales_config.xml')
        .readAsStringSync();
    final offered = RegExp('android:name="([^"]+)"')
        .allMatches(config)
        .map((match) => match.group(1));

    expect(offered, unorderedEquals(languages));
  });
}
