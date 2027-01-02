import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';
import 'package:ucuzpark/presentation/main/open_data.dart';
import 'package:ucuzpark/presentation/map/map_canvas.dart';
import 'package:ucuzpark/presentation/map/map_layout.dart';
import 'package:ucuzpark/presentation/navigation/app_address.dart';
import 'package:ucuzpark/presentation/results/results_cubit.dart';

/// What the map shows for an [address] with the [data] that is there.
ParkingMapContent mapContentOf(
  AppAddress address,
  OpenData data, {
  required GeoPoint? phone,
}) {
  final AppAddress(:destination, :radiusInMeters) = address;
  final options = data.options;
  final selected = switch (data.carPark?.state) {
    CarParkLoaded(:final option) => option,
    _ => null,
  };
  // One that was added because there is no good one in the circle.
  final outside = options
      .where((option) => (option.meters ?? 0) > radiusInMeters)
      .firstOrNull;

  return ParkingMapContent(
    area: switch ((selected, destination)) {
      (final carPark?, null) => MapArea.around(
        carPark.carPark.location,
        radiusInMeters: 160,
      ),
      (final carPark?, final destination?) => MapArea([
        destination.location,
        carPark.carPark.location,
        ...?carPark.detail?.outline,
      ]),
      (null, final destination?) => MapArea.around(
        destination.location,
        radiusInMeters: outside == null
            ? radiusInMeters.toDouble()
            : outside.meters! * 1.3,
      ),
      (null, null) => null,
    },
    options: options,
    hasPrices: data.results?.state is ResultsLoaded,
    selected: selected,
    destination: destination,
    target: data.carPark == null ? outside : selected,
    radiusInMeters: destination == null || data.carPark != null
        ? null
        : radiusInMeters,
    phone: phone,
  );
}
