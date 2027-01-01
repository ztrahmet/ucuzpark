import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

/// A car park, judged for one search.
class ParkingOption extends Equatable {
  const ParkingOption({
    required this.known,
    required this.areFreeSpacesOutdated,
    required this.kurus,
    required this.longestStay,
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

    OpeningStatus? statusFor(Duration stay) {
      return carPark.openingHours?.statusFor(arrival: arrival, stay: stay);
    }

    final openingStatus = statusFor(stay);
    // The tariff only counts during the operating hours.
    final isUnattended =
        carPark.isOnStreet && openingStatus == OpeningStatus.closed;
    final price = detail == null || isUnattended
        ? null
        : parseTariff(detail.data.tariff)
              .priceFor(stay, freeMinutes: carPark.freeMinutes);
    final longest = Duration(minutes: price?.maxMinutes ?? 0);
    final canStayLonger =
        longest > stay &&
        (statusFor(longest) ?? OpeningStatus.open) == OpeningStatus.open;

    return ParkingOption(
      known: known,
      areFreeSpacesOutdated: freeSpaces?.isOutdated(now: arrival) ?? false,
      kurus: price?.kurus,
      longestStay: canStayLonger ? longest : null,
      meters: carPark.location.metersTo(search.destination.location),
      openingStatus: openingStatus,
      dataFrom: known.dataFrom(now: now),
    );
  }

  final KnownCarPark known;

  /// Whether [freeSpaces] may be wrong on arrival.
  final bool areFreeSpacesOutdated;

  /// The estimated total price in kuruş, or null if it is unknown.
  final int? kurus;

  /// Up to which stay the price is the same. Null if that is not longer than
  /// the stay of the search, or not possible because of the opening hours.
  final Duration? longestStay;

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
    kurus,
    longestStay,
    meters,
    openingStatus,
    dataFrom,
  ];
}
