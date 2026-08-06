import 'package:ucuzpark/domain/errors/api_exception.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_results.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/opening_hours.dart';

/// 12:00 in Istanbul.
final testTime = DateTime.utc(2026, 6, 15, 9);

const testSearch = ParkingSearch(
  destination: Place(name: 'Moda', area: 'Kadıköy', location: GeoPoint(41, 29)),
  stay: Duration(hours: 3),
  radius: SearchRadius.km1,
);

/// A valid car park for tests that only care about some of its values.
CarPark testCarPark({
  int id = 7,
  GeoPoint location = const GeoPoint(41, 29),
  int listedFreeSpaces = 40,
  String workHours = '24 Saat',
  int freeMinutes = 0,
}) {
  return CarPark(
    id: id,
    name: 'Test Otoparkı $id',
    district: 'KADIKÖY',
    location: location,
    type: CarParkType.openAir,
    capacity: 100,
    listedFreeSpaces: listedFreeSpaces,
    workHours: workHours,
    freeMinutes: freeMinutes,
  );
}

CarParkDetail testCarParkDetail({
  int carParkId = 7,
  String tariff = '0-1 Saat : 110,00;Tam Gün : 370,00',
  int? freeSpaces = 40,
}) {
  return CarParkDetail(
    carParkId: carParkId,
    address: 'Test Sokak 1',
    tariff: tariff,
    freeSpaces: freeSpaces,
    updatedAt: freeSpaces == null ? null : testTime,
  );
}

ParkingOption testOption({
  int id = 7,
  bool hasDetail = true,
  int? kurus = 17000,
  double meters = 350,
  int? freeSpaces = 40,
  bool areFreeSpacesOutdated = false,
  String workHours = '24 Saat',
  OpeningStatus? openingStatus = OpeningStatus.open,
}) {
  return ParkingOption(
    carPark: testCarPark(id: id, workHours: workHours),
    detail: hasDetail ? testCarParkDetail(carParkId: id) : null,
    kurus: kurus,
    meters: meters,
    freeSpaces: freeSpaces,
    freeSpacesAt: testTime,
    areFreeSpacesOutdated: areFreeSpacesOutdated,
    openingStatus: openingStatus,
  );
}

ParkingResults testResults(List<ParkingOption> options, {ApiException? error}) {
  return ParkingResults(options: options, loadedAt: testTime, error: error);
}
