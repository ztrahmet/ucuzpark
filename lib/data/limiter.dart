import 'dart:async';
import 'dart:collection';

/// Runs at most [limit] actions at a time. The others wait for their turn.
class Limiter {
  Limiter(this.limit);

  final int limit;

  final _waiting = Queue<Completer<void>>();
  int _running = 0;

  Future<T> run<T>(Future<T> Function() action) async {
    if (_running == limit) {
      final turn = Completer<void>();
      _waiting.add(turn);
      // The one that has ended hands over its place, so it stays counted.
      await turn.future;
    } else {
      _running++;
    }

    try {
      return await action();
    } finally {
      if (_waiting.isEmpty) {
        _running--;
      } else {
        _waiting.removeFirst().complete();
      }
    }
  }
}
