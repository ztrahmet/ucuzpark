import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// What Android may copy from the phone. Without the right rules, it copies
/// everything to the Google account of the user.
void main() {
  String read(String file) =>
      File('android/app/src/main/$file').readAsStringSync();

  /// What is between the start and the end of an [element].
  String inside(String element, String xml) =>
      RegExp('<$element>(.*)</$element>', dotAll: true).firstMatch(xml)![1]!;

  const database =
      r'<include\s+domain="root"\s+path="app_flutter/ucuzpark.sqlite"';

  test('the app uses the rules for copying its data', () {
    final manifest = read('AndroidManifest.xml');

    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
  });

  test('destinations move to a new phone, but not to a Google account', () {
    final rules = read('res/xml/data_extraction_rules.xml');
    final cloud = inside('cloud-backup', rules);

    expect(cloud, isNot(contains('<include')));
    expect(
      RegExp(r'<exclude domain="(\w+)" path="\." />')
          .allMatches(cloud)
          .map((match) => match[1]),
      unorderedEquals([
        for (final area in ['root', 'file', 'database', 'sharedpref']) ...[
          area,
          'device_$area',
        ],
        'external',
      ]),
    );
    expect(
      inside('device-transfer', rules).trim(),
      matches(RegExp('^$database />\$')),
    );
  });

  test('the same is true for Android 11 and earlier', () {
    expect(
      inside('full-backup-content', read('res/xml/backup_rules.xml')).trim(),
      matches(
        RegExp('^$database\\s+requireFlags="deviceToDeviceTransfer" />\$'),
      ),
    );
  });
}
