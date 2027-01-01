import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/tariff/tariff.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

/// A car park, judged for one search.
class ParkingOption extends Equatable {
  const ParkingOption({
    required this.known,
    required this.areFreeSpacesOutdated,
    required this.price,
    required this.meters,
    required this.openingStatus,
    required this.dataFrom,
  });

  factory ParkingOption.evaluate(
    KnownCarPark known,
    ParkingSearch search, {
    required DateTime now,
  }) {
    final KnownCarPark(:carPark, :detail, :freeSpaces) = known;
    final arrival = search.visit.arrivalAt(now);
    final stay = search.visit.stay;

    final openingStatus = carPark.openingHours?.statusFor(
      arrival: arrival,
      stay: stay,
    );
    // The tariff only counts during the operating hours.
    final isUnattended =
        carPark.isOnStreet && openingStatus == OpeningStatus.closed;

    return ParkingOption(
      known: known,
      areFreeSpacesOutdated: freeSpaces?.isOutdated(now: arrival) ?? false,
      price: detail == null || isUnattended
          ? null
          : parseTariff(detail.data.tariff)
                .priceFor(stay, freeMinutes: carPark.freeMinutes),
      meters: carPark.location.metersTo(search.destination.location),
      openingStatus: openingStatus,
      dataFrom: known.dataFrom(now: now),
    );
  }

  final KnownCarPark known;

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

  CarPark get carPark => known.carPark;

  /// Null if it could not be loaded.
  CarParkDetail? get detail => known.detail?.data;

  /// The latest known free spaces. Null if they are unknown.
  FreeSpaces? get freeSpaces => known.freeSpaces;

  int? get kurus => price?.kurus;

  bool get isFull => freeSpaces?.count == 0;

  /// On-street parking has no gate. Outside its hours, only nobody is there.
  bool get isClosed =>
      openingStatus == OpeningStatus.closed && !carPark.isOnStreet;

  /// Whether the user can leave with the car at the end of the stay. Unknown
  /// hours count as yes.
  bool get fitsStay => switch (openingStatus) {
    OpeningStatus.open || null => true,
    OpeningStatus.closesDuringStay ||
    OpeningStatus.closed => carPark.isOnStreet,
  };

  /// Whether a driver can probably park here. Unknown values count as yes, and
  /// so does a car park that was full a while ago.
  bool get isAvailable => !isClosed && (!isFull || areFreeSpacesOutdated);

  @override
  List<Object?> get props => [
    known,
    areFreeSpacesOutdated,
    price,
    meters,
    openingStatus,
    dataFrom,
  ];
}
