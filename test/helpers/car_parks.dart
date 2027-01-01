import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/tariff/tariff.dart';

/// 12:00 in Istanbul.
final testTime = DateTime.utc(2026, 6, 15, 9);

const testSearch = ParkingSearch(
  destination: Place(name: 'Moda', area: 'Kadıköy', location: GeoPoint(41, 29)),
  visit: Visit(stay: Duration(hours: 3)),
  radiusInMeters: 1000,
);

/// A valid car park for tests that only care about some of its values.
CarPark testCarPark({
  int id = 7,
  GeoPoint location = const GeoPoint(41, 29),
  String workHours = '24 Saat',
  int freeMinutes = 0,
  CarParkType type = CarParkType.openAir,
}) {
  return CarPark(
    id: id,
    name: 'Test Otoparkı $id',
    location: location,
    type: type,
    capacity: 100,
    workHours: workHours,
    freeMinutes: freeMinutes,
  );
}

/// The answer of the source for one car park. The free spaces are null if they
/// were never measured.
DetailAnswer testDetail({
  String tariff = '0-1 Saat : 110,00;Tam Gün : 370,00',
  int? freeSpaces = 40,
}) {
  return (
    detail: CarParkDetail(
      address: 'Test Sokak 1',
      tariff: tariff,
      isMeasured: freeSpaces != null,
    ),
    freeSpaces: _measured(freeSpaces),
  );
}

ParkingOption testOption({
  int id = 7,
  bool hasDetail = true,
  int? kurus = 17000,
  double meters = 350,
  int? freeSpaces = 40,
  bool areFreeSpacesOutdated = false,
  int freeMinutes = 0,
  String workHours = '24 Saat',
  OpeningStatus? openingStatus = OpeningStatus.open,
  CarParkType type = CarParkType.openAir,
  DateTime? dataFrom,
}) {
  return ParkingOption(
    known: KnownCarPark(
      carPark: testCarPark(
        id: id,
        workHours: workHours,
        freeMinutes: freeMinutes,
        type: type,
      ),
      listedAt: testTime,
      detail: hasDetail
          ? (data: testDetail().detail, loadedAt: testTime)
          : null,
      freeSpaces: _measured(freeSpaces),
    ),
    price: kurus == null ? null : PriceStep(maxMinutes: 240, kurus: kurus),
    meters: meters,
    areFreeSpacesOutdated: areFreeSpacesOutdated,
    openingStatus: openingStatus,
    dataFrom: dataFrom ?? testTime,
  );
}

FreeSpaces? _measured(int? count) {
  return count == null ? null : FreeSpaces(count, measuredAt: testTime);
}
