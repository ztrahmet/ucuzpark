import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/limited_concurrency.dart';

void main() {
  group('forEachLimited', () {
    test('never runs more actions than the limit', () async {
      final running = <int, Completer<void>>{};
      final started = <int>[];

      final done = forEachLimited([1, 2, 3, 4, 5], limit: 2, (item) {
        started.add(item);
        return (running[item] = Completer<void>()).future;
      });
      expect(started, [1, 2]);

      running[2]!.complete();
      await pumpEventQueue();
      expect(started, [1, 2, 3]);

      for (final item in [1, 3, 4, 5]) {
        running[item]!.complete();
        await pumpEventQueue();
      }
      await done;
      expect(started, [1, 2, 3, 4, 5]);
    });

    test('finishes when there is nothing to do', () async {
      await expectLater(
        forEachLimited(<int>[], (_) async => fail('No item'), limit: 4),
        completes,
      );
    });
  });
}
