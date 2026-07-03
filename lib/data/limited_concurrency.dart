/// Runs [action] for all [items], with at most [limit] running at a time.
Future<void> forEachLimited<T>(
  Iterable<T> items,
  Future<void> Function(T item) action, {
  required int limit,
}) async {
  final remaining = items.iterator;

  // All workers take their next item from the same iterator. That is safe,
  // because Dart code only gives way to other code at an await.
  Future<void> work() async {
    while (remaining.moveNext()) {
      await action(remaining.current);
    }
  }

  await Future.wait([for (var i = 0; i < limit; i++) work()]);
}
