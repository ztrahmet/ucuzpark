import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/limiter.dart';

void main() {
  group('Limiter', () {
    late Limiter limiter;
    late List<int> started;
    late Map<int, Completer<int>> running;

    setUp(() {
      limiter = Limiter(2);
      started = [];
      running = {};
    });

    Future<int> run(int item) => limiter.run(() {
      started.add(item);
      return (running[item] = Completer<int>()).future;
    });

    test('never runs more actions than the limit', () async {
      final results = Future.wait([for (var i = 1; i <= 5; i++) run(i)]);
      await pumpEventQueue();
      expect(started, [1, 2]);

      running[2]!.complete(2);
      await pumpEventQueue();
      expect(started, [1, 2, 3]);

      for (final item in [1, 3, 4, 5]) {
        running[item]!.complete(item);
        await pumpEventQueue();
      }
      expect(await results, [1, 2, 3, 4, 5]);
    });

    test('goes on after an error, and is free again in the end', () async {
      final failing = run(1);
      final waiting = [run(2), run(3)];
      await pumpEventQueue();

      running[1]!.completeError(StateError('Broken'));
      await expectLater(failing, throwsStateError);
      await pumpEventQueue();
      expect(started, [1, 2, 3]);
      running[2]!.complete(2);
      running[3]!.complete(3);
      await Future.wait(waiting);

      started.clear();
      unawaited(Future.wait([run(4), run(5), run(6)]));
      await pumpEventQueue();
      expect(started, [4, 5]);
    });
  });
}
