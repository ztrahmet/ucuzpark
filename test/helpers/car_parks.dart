import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';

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
    updatedAt: freeSpaces == null ? null : DateTime.utc(2026, 6, 15, 9),
  );
}
