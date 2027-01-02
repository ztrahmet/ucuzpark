import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';

/// Knows whether the services can be reached, from the networks of the phone
/// and from how the last request ended.
class Connection(Stream<List<ConnectivityResult>> networks) {
  this {
    networks
        .map((networks) => !networks.contains(ConnectivityResult.none))
        // The phone repeats itself, which says nothing about the services.
        .distinct()
        .listen((hasNetwork) => _isOnline.value = hasNetwork);
  }

  final ValueNotifier<bool> _isOnline = ValueNotifier(true);

  ValueListenable<bool> get isOnline => _isOnline;

  /// Runs [load] and learns from it. A phone can also have a network that does
  /// not work.
  Future<T> watch<T>(Future<T> Function() load) async {
    try {
      final result = await load();
      _isOnline.value = true;
      return result;
    } on ApiException catch (error) {
      // Any other error is an answer of the service.
      _isOnline.value = error is! NoConnectionException;
      rethrow;
    }
  }
}
