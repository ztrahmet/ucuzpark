import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test. Texts get the real font, so they are as wide as in
/// the app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final font = File('assets/fonts/Onest.ttf').readAsBytesSync();
  final loader = FontLoader('Onest')
    ..addFont(Future.syncValue(ByteData.sublistView(font)));
  await loader.load();
  await testMain();
}
