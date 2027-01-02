import 'dart:async';

import 'package:ucuzpark/domain/errors/api_exception.dart';

/// Why [load] failed, or null if it did not.
///
/// Anything but an [ApiException] is a mistake in the app. It is still reported
/// as one, but the page must not load forever.
Future<ApiException?> errorOf(Future<void> Function() load) async {
  try {
    await load();
    return null;
  } on ApiException catch (error) {
    return error;
  } on Object catch (error, stackTrace) {
    Zone.current.handleUncaughtError(error, stackTrace);
    return const UnexpectedResponseException();
  }
}
