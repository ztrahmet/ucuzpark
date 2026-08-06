import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/free_spaces_age.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

/// A car park, judged for one destination and one stay.
class ParkingOption extends Equatable {
  const ParkingOption({
    required this.carPark,
    required this.detail,
    required this.kurus,
    required this.meters,
    required this.freeSpaces,
    required this.freeSpacesAt,
    required this.areFreeSpacesOutdated,
    required this.openingStatus,
  });

  /// Judges [carPark]. Its [detail] is null if it could not be loaded.
  ///
  /// Free spaces come from the list that was loaded at [listLoadedAt], because
  /// the detail may be hours old. Without that time, the detail must be fresh.
  factory ParkingOption.evaluate({
    required CarPark carPark,
    required CarParkDetail? detail,
    required GeoPoint destination,
    required DateTime arrival,
    required Duration stay,
    required DateTime? listLoadedAt,
  }) {
    final freeSpacesAt = listLoadedAt ?? detail?.updatedAt;

    return ParkingOption(
      carPark: carPark,
      detail: detail,
      kurus: detail == null
          ? null
          : parseTariff(
              detail.tariff,
            ).kurusFor(stay, freeMinutes: carPark.freeMinutes),
      meters: carPark.location.metersTo(destination),
      freeSpaces: listLoadedAt == null
          ? detail?.freeSpaces
          : _knownFreeSpaces(carPark, detail),
      freeSpacesAt: freeSpacesAt,
      areFreeSpacesOutdated: isTooOldForFreeSpaces(freeSpacesAt, now: arrival),
      openingStatus: OpeningHours.tryParse(
        carPark.workHours,
      )?.statusFor(arrival: arrival, stay: stay),
    );
  }

  final CarPark carPark;
  final CarParkDetail? detail;

  /// The estimated total price in kuruş, or null if it is unknown.
  final int? kurus;

  /// Straight-line distance to the destination.
  final double meters;

  /// Null if unknown.
  final int? freeSpaces;

  /// The time that [freeSpaces] is from. Null if there is none.
  final DateTime? freeSpacesAt;

  /// Whether [freeSpaces] may be wrong by now.
  final bool areFreeSpacesOutdated;

  /// Null if the opening hours could not be read.
  final OpeningStatus? openingStatus;

  static int? _knownFreeSpaces(CarPark carPark, CarParkDetail? detail) {
    // The list says 1 when it has no data. A car park that has been measured
    // before may really have 1 free space.
    final mayBePlaceholder = detail?.updatedAt == null;
    if (carPark.listedFreeSpaces == 1 && mayBePlaceholder) return null;
    return carPark.listedFreeSpaces;
  }

  bool get isFull => freeSpaces == 0;

  bool get isClosed => openingStatus == OpeningStatus.closed;

  /// Whether a driver can probably park here. Unknown values count as yes, and
  /// so does a car park that was full a while ago.
  bool get isAvailable => !isClosed && (!isFull || areFreeSpacesOutdated);

  @override
  List<Object?> get props => [
    carPark,
    detail,
    kurus,
    meters,
    freeSpaces,
    freeSpacesAt,
    areFreeSpacesOutdated,
    openingStatus,
  ];
}
