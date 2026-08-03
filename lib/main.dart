import 'package:flutter/widgets.dart';
import 'package:ucuzpark/app/app.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/http/http_client.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/data/map/map_tiles.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';

void main() {
  final httpClient = createHttpClient();

  runApp(
    UcuzParkApp(
      parkingRepository: ParkingRepository(
        IsparkApi(httpClient),
        AppDatabase(),
      ),
      placeRepository: PlaceRepository(PhotonApi(httpClient)),
      locationService: LocationService(),
      mapTiles: const MapTiles(),
      linkOpener: const LinkOpener(),
    ),
  );
}
