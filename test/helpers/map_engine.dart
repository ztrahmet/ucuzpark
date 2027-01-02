import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_native_ffi/maplibre_native_ffi.dart';

/// The real engine of the map, without a screen. It is gone after the test.
Future<MapHandle> startMapEngine() async {
  final runtime = RuntimeHandle.create();
  addTearDown(runtime.release);
  final map = runtime.createMap(
    const MapCreateOptions(
      initialExtent: LogicalExtent(width: 390, height: 844, scaleFactor: 1),
    ),
  );
  addTearDown(map.release);
  await map.ready;
  return map;
}
