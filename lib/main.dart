import 'package:flutter/widgets.dart';
import 'package:ucuzpark/app/app.dart';
import 'package:ucuzpark/data/http/http_client.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';

void main() {
  final httpClient = createHttpClient();

  runApp(
    UcuzParkApp(
      placeRepository: PlaceRepository(PhotonApi(httpClient)),
      locationService: LocationService(),
    ),
  );
}
