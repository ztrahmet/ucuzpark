import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/http/limiter.dart';

void main() {
  test(
    'Limiter goes on after an error, and is free again in the end',
    () async {
      final limiter = Limiter(2);
      final started = <int>[];
      final running = <int, Completer<int>>{};
      Future<int> run(int item) => limiter.run(() {
        started.add(item);
        return (running[item] = Completer<int>()).future;
      });

      final failing = run(1);
      final waiting = [run(2), run(3)];
      await pumpEventQueue();
      expect(started, [1, 2]);

      running[1]!.completeError(StateError('Broken'));
      await expectLater(failing, throwsStateError);
      await pumpEventQueue();
      expect(started, [1, 2, 3]);
      running[2]!.complete(2);
      running[3]!.complete(3);
      expect(await Future.wait(waiting), [2, 3]);

      started.clear();
      unawaited(Future.wait([run(4), run(5), run(6)]));
      await pumpEventQueue();
      expect(started, [4, 5]);
    },
  );
}
