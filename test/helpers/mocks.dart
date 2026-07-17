import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ucuzpark/data/ispark/ispark_api.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/data/location/location_service.dart';
import 'package:ucuzpark/data/repositories/parking_repository.dart';
import 'package:ucuzpark/data/repositories/place_repository.dart';

class MockIsparkApi extends Mock implements IsparkApi {}

class MockGeolocator extends Mock implements GeolocatorPlatform {}

class MockLinkOpener extends Mock implements LinkOpener {}

class MockLocationService extends Mock implements LocationService {}

class MockParkingRepository extends Mock implements ParkingRepository {}

class MockPlaceRepository extends Mock implements PlaceRepository {}
