import 'dart:convert';
import 'dart:io';

/// The decoded content of `test/fixtures/ispark/<name>.json`.
Object? readIsparkFixture(String name) {
  return jsonDecode(readIsparkFixtureText(name));
}

String readIsparkFixtureText(String name) {
  return File('test/fixtures/ispark/$name.json').readAsStringSync();
}
