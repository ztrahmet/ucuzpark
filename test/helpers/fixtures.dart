import 'dart:convert';
import 'dart:io';

/// The decoded content of `test/fixtures/<name>.json`.
Object? readFixture(String name) => jsonDecode(readFixtureText(name));

String readFixtureText(String name) {
  return File('test/fixtures/$name.json').readAsStringSync();
}
