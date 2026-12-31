import 'dart:async';

/// The result of [action], and the errors that nobody caught meanwhile.
Future<(T, List<Object>)> runWithErrors<T>(Future<T> Function() action) async {
  final errors = <Object>[];
  // Errors do not leave their zone, so the result needs its own way out.
  final result = Completer<T>();
  unawaited(
    runZonedGuarded(
      () async => result.complete(await action()),
      (error, _) => errors.add(error),
    ),
  );
  return (await result.future, errors);
}
