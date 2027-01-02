import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';
import 'package:ucuzpark/domain/models/geo_point.dart';
import 'package:ucuzpark/domain/models/known_car_park.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/park_and_ride.dart';
import 'package:ucuzpark/domain/tariff/tariff.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';

/// A car park, judged for one visit.
class const ParkingOption({
  required final KnownCarPark known,

  /// Whether [freeSpaces] may be wrong on arrival.
  required final bool areFreeSpacesOutdated,

  /// Whether the user arrives so late that nobody knows the free spaces.
  required final bool isLater,

  /// The estimated total price in kuruş for this user, or null if unknown.
  required final int? kurus,

  /// The same without the discount for Park and Ride.
  required final int? normalKurus,

  /// Up to which stay the price is the same. Null if that is not longer than
  /// the stay of the search, or not possible because of the opening hours.
  required final Duration? longestStay,

  /// Straight-line distance to the destination, if there is one.
  required final double? meters,

  /// Null if the opening hours could not be read.
  required final OpeningStatus? openingStatus,

  /// Null if it never closes, or is closed when the user leaves or arrives.
  required final Duration? openAfterLeaving,

  /// Whether users of Park and Ride pay half here.
  required final bool hasParkAndRide,

  /// What each length of stay costs this user.
  required final List<PriceStep> priceSteps,

  /// When the data was loaded. If some of it is out of date, the time of that.
  required final DateTime dataFrom,
}) extends Equatable {
  factory evaluate(
    KnownCarPark known,
    Visit visit, {
    required DateTime now,
    GeoPoint? destination,
    bool usesParkAndRide = false,
  }) {
    final KnownCarPark(:carPark, :detail, :freeSpaces) = known;
    final Visit(:stay) = visit;
    final arrival = visit.arrivalAt(now);

    OpeningStatus? statusFor(Duration stay) {
      return carPark.openingHours?.statusFor(arrival: arrival, stay: stay);
    }

    final openingStatus = statusFor(stay);
    // The tariff only counts while somebody works there.
    final isUnattended = carPark.isOnStreet && openingStatus == .closed;
    final freeMinutes = detail?.data.freeMinutes ?? 0;
    final tariff = parseTariff(detail?.data.tariff ?? '');
    final price = isUnattended
        ? null
        : tariff.priceFor(stay, freeMinutes: freeMinutes);
    final longest = Duration(minutes: price?.maxMinutes ?? 0);
    final canStayLonger =
        longest > stay &&
        statusFor(longest) != .closesDuringStay &&
        openingStatus != .closed;

    final hasParkAndRide = ParkAndRide.isOffered(carPark.id, time: arrival);
    int? charged(int? kurus) => hasParkAndRide && usesParkAndRide
        ? ParkAndRide.discounted(kurus)
        : kurus;

    return ParkingOption(
      known: known,
      areFreeSpacesOutdated: freeSpaces?.isOutdated(now: arrival) ?? false,
      isLater: arrival.difference(now) > FreeSpaces.maxAge,
      kurus: charged(price?.kurus),
      normalKurus: price?.kurus,
      longestStay: canStayLonger ? longest : null,
      meters: destination == null
          ? null
          : carPark.location.metersTo(destination),
      openingStatus: openingStatus,
      openAfterLeaving: carPark.openingHours?.openAfterLeaving(
        arrival: arrival,
        stay: stay,
      ),
      hasParkAndRide: hasParkAndRide,
      priceSteps: [
        for (final step in tariff.changes(freeMinutes: freeMinutes))
          PriceStep(maxMinutes: step.maxMinutes, kurus: charged(step.kurus)!),
      ],
      dataFrom: known.dataFrom(now: now),
    );
  }

  static const _soon = Duration(hours: 1);

  CarPark get carPark => known.carPark;

  /// Null if it could not be loaded.
  CarParkDetail? get detail => known.detail?.data;

  /// The latest known free spaces. Null if they are unknown.
  FreeSpaces? get freeSpaces => known.freeSpaces;

  bool get isFull => freeSpaces?.count == 0;

  /// Whether the last free spaces may be gone on arrival.
  bool get hasFewSpaces {
    final free = freeSpaces?.count ?? 0;
    return free > 0 &&
        !areFreeSpacesOutdated &&
        (free <= 5 || free < carPark.capacity * 0.05);
  }

  /// On-street parking has no gate. Outside its hours, only nobody is there.
  bool get isClosed => openingStatus == .closed && !carPark.isOnStreet;

  /// Whether nobody can get the car for a part of the stay.
  bool get isClosedInBetween =>
      openingStatus == .closedInBetween && !carPark.isOnStreet;

  /// Whether the car would be locked in at the end of the stay.
  bool get closesTooEarly =>
      openingStatus == .closesDuringStay && !carPark.isOnStreet;

  /// Whether it closes so soon after the stay that a delay is a problem.
  bool get closesSoonAfter {
    final left = openAfterLeaving;
    return left != null && left <= _soon && !carPark.isOnStreet;
  }

  /// Whether a driver can probably park here. Unknown values count as yes, and
  /// so does a car park that was full a while ago.
  bool get isAvailable => !isClosed && (!isFull || areFreeSpacesOutdated);

  /// Whether the user can park here for the whole stay at a known price.
  bool get isGoodMatch => _isUsable && kurus != null;

  /// Whether this is a [isGoodMatch], or could turn out to be one when its
  /// price is loaded.
  bool get mayBeGoodMatch => _isUsable && (kurus != null || detail == null);

  bool get _isUsable => isAvailable && !closesTooEarly;

  @override
  List<Object?> get props => [
    known,
    areFreeSpacesOutdated,
    isLater,
    kurus,
    normalKurus,
    longestStay,
    meters,
    openingStatus,
    openAfterLeaving,
    hasParkAndRide,
    priceSteps,
    dataFrom,
  ];
}
