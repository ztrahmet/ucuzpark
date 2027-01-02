import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/app/app.dart';
import 'package:ucuzpark/data/database/app_database.dart';
import 'package:ucuzpark/data/http/http_client.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/phone/link_opener.dart';
import 'package:ucuzpark/data/phone/location_service.dart';
import 'package:ucuzpark/data/photon/photon_api.dart';
import 'package:ucuzpark/data/repositories/connection.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';
import 'package:ucuzpark/data/repositories/settings_repository.dart';
import 'package:ucuzpark/presentation/map/maplibre_canvas.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Onest (font)',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });

  final httpClient = createHttpClient();
  final database = AppDatabase();
  final connection = Connection(Connectivity().onConnectivityChanged);
  final settingsRepository = SettingsRepository(database);

  runApp(
    UcuzParkApp(
      parkingRepository: ParkingRepository(
        IsparkApi(httpClient),
        database,
        connection,
      ),
      placeRepository: PlaceRepository(
        PhotonApi(httpClient),
        database,
        connection,
      ),
      settingsRepository: settingsRepository,
      // Known before the first frame, so the theme does not change then.
      settings: await settingsRepository.load(),
      locationService: LocationService(),
      mapCanvas: MapLibreCanvas(),
      linkOpener: const LinkOpener(),
      connection: connection,
    ),
  );
}
