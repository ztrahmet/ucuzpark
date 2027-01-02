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
  int capacity = 100,
  CarParkType type = CarParkType.openAir,
}) {
  return CarPark(
    id: id,
    name: 'Test Otoparkı $id',
    location: location,
    type: type,
    capacity: capacity,
    workHours: workHours,
  );
}

/// The answer of the source for one car park. The free spaces are null if they
/// were never measured.
DetailAnswer testDetail({
  String tariff = '0-1 Saat : 110,00;Tam Gün : 370,00',
  int freeMinutes = 0,
  int? freeSpaces = 40,
  int? monthlyLira,
  List<GeoPoint> outline = const [],
}) {
  return (
    detail: CarParkDetail(
      address: 'Test Sokak 1',
      tariff: tariff,
      freeMinutes: freeMinutes,
      isMeasured: freeSpaces != null,
      monthlyLira: monthlyLira,
      outline: outline,
    ),
    freeSpaces: _measured(freeSpaces),
  );
}

ParkingOption testOption({
  int id = 7,
  bool hasDetail = true,
  int? kurus = 17000,
  int? normalKurus,
  Duration? longestStay,
  double? meters = 350,
  int? freeSpaces = 40,
  Duration ageOfFreeSpaces = Duration.zero,
  bool areFreeSpacesOutdated = false,
  bool isLater = false,
  bool hasParkAndRide = false,
  String workHours = '24 Saat',
  OpeningStatus? openingStatus = OpeningStatus.open,
  Duration? openAfterLeaving,
  CarParkType type = CarParkType.openAir,
  GeoPoint location = const GeoPoint(41, 29),
  int? monthlyLira,
  List<GeoPoint> outline = const [],
  List<PriceStep> priceSteps = const [
    PriceStep(maxMinutes: 60, kurus: 11000),
    PriceStep(maxMinutes: 240, kurus: 17000),
    PriceStep(maxMinutes: 1440, kurus: 37000),
  ],
  DateTime? listedAt,
  DateTime? dataFrom,
}) {
  return ParkingOption(
    known: KnownCarPark(
      carPark: testCarPark(
        id: id,
        workHours: workHours,
        type: type,
        location: location,
      ),
      listedAt: listedAt ?? testTime,
      detail: hasDetail
          ? (
              data: testDetail(
                monthlyLira: monthlyLira,
                outline: outline,
              ).detail,
              loadedAt: testTime,
            )
          : null,
      freeSpaces: _measured(freeSpaces, age: ageOfFreeSpaces),
    ),
    kurus: kurus,
    normalKurus: normalKurus ?? kurus,
    longestStay: longestStay,
    meters: meters,
    areFreeSpacesOutdated: areFreeSpacesOutdated,
    isLater: isLater,
    openingStatus: openingStatus,
    openAfterLeaving: openAfterLeaving,
    hasParkAndRide: hasParkAndRide,
    priceSteps: hasDetail ? priceSteps : const [],
    dataFrom: dataFrom ?? testTime,
  );
}

FreeSpaces? _measured(int? count, {Duration age = Duration.zero}) {
  return count == null
      ? null
      : FreeSpaces(count, measuredAt: testTime.subtract(age));
}
