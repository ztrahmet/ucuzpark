import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/domain/errors/api_exception.dart';

void main() {
  late StreamController<List<ConnectivityResult>> networks;
  late Connection connection;

  setUp(() {
    networks = StreamController(sync: true);
    connection = Connection(networks.stream);
  });

  Future<void> fail(ApiException error) => expectLater(
    connection.watch(() async => throw error),
    throwsA(same(error)),
  );

  test('Connection learns from every request', () async {
    expect(connection.isOnline.value, isTrue);

    await fail(const NoConnectionException());
    expect(connection.isOnline.value, isFalse);
    // An error is an answer too.
    await fail(const ServerErrorException(503));
    expect(connection.isOnline.value, isTrue);

    await fail(const NoConnectionException());
    expect(await connection.watch(() async => 7), 7);
    expect(connection.isOnline.value, isTrue);
  });

  test('Connection knows at once when the phone has no network', () {
    networks.add([.none]);
    expect(connection.isOnline.value, isFalse);

    networks.add([.wifi]);
    expect(connection.isOnline.value, isTrue);
  });

  test('a network that does not work is no connection', () async {
    networks.add([.wifi]);
    await fail(const NoConnectionException());

    // Android repeats itself, for example when the signal changes.
    networks
      ..add([.wifi])
      ..add([.mobile]);
    expect(connection.isOnline.value, isFalse);
  });
}
