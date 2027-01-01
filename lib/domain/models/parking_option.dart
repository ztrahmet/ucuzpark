import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/tariff/tariff.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

/// A car park, judged for one search.
class ParkingOption extends Equatable {
  const ParkingOption({
    required this.carPark,
    required this.detail,
    required this.freeSpaces,
    required this.areFreeSpacesOutdated,
    required this.price,
    required this.meters,
    required this.openingStatus,
    required this.dataFrom,
  });

  factory ParkingOption.evaluate({
    required CarPark carPark,
    required CarParkDetail? detail,
    required FreeSpaces? freeSpaces,
    required DateTime dataFrom,
    required ParkingSearch search,
    required DateTime now,
  }) {
    final arrival = search.visit.arrivalAt(now);
    final stay = search.visit.stay;

    return ParkingOption(
      carPark: carPark,
      detail: detail,
      freeSpaces: freeSpaces,
      areFreeSpacesOutdated: freeSpaces?.isOutdated(now: arrival) ?? false,
      price: detail == null
          ? null
          : parseTariff(detail.tariff)
                .priceFor(stay, freeMinutes: carPark.freeMinutes),
      meters: carPark.location.metersTo(search.destination.location),
      openingStatus: OpeningHours.tryParse(carPark.workHours)
          ?.statusFor(arrival: arrival, stay: stay),
      dataFrom: dataFrom,
    );
  }

  final CarPark carPark;

  /// Null if it could not be loaded.
  final CarParkDetail? detail;

  /// The latest known free spaces. Null if they are unknown.
  final FreeSpaces? freeSpaces;

  /// Whether [freeSpaces] may be wrong on arrival.
  final bool areFreeSpacesOutdated;

  /// The estimated total price, or null if it is unknown.
  final PriceStep? price;

  /// Straight-line distance to the destination.
  final double meters;

  /// Null if the opening hours could not be read.
  final OpeningStatus? openingStatus;

  /// When the data was loaded. If some of it is out of date, the time of that.
  final DateTime dataFrom;

  int? get kurus => price?.kurus;

  bool get isFull => freeSpaces?.count == 0;

  bool get isClosed => openingStatus == OpeningStatus.closed;

  /// Whether a driver can probably park here. Unknown values count as yes, and
  /// so does a car park that was full a while ago.
  bool get isAvailable => !isClosed && (!isFull || areFreeSpacesOutdated);

  @override
  List<Object?> get props => [
    carPark,
    detail,
    freeSpaces,
    areFreeSpacesOutdated,
    price,
    meters,
    openingStatus,
    dataFrom,
  ];
}
