import 'package:intl/intl.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/l10n/l10n.dart';

/// Turns values into texts in the current language.
extension Format on AppLocalizations {
  String duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % Duration.minutesPerHour;

    if (hours == 0) return durationMinutes(minutes);
    if (minutes == 0) return durationHours(hours);
    return durationHoursMinutes(hours, minutes);
  }

  /// How long ago something was, for example "5 min ago". Without minutes from
  /// one hour on.
  String age(Duration age) {
    if (age.inMinutes < 1) return durationJustNow;
    return durationAgo(
      age.inHours == 0
          ? durationMinutes(age.inMinutes)
          : durationHours(age.inHours),
    );
  }

  /// Rounds to 10 m, or to 0.1 km from 1 km on.
  String distance(num meters) {
    final rounded = (meters / 10).round() * 10;
    if (rounded < 1000) return distanceMeters(rounded);
    return distanceKilometers((meters / 100).round() / 10);
  }

  /// Shows kuruş only when there are any: "₺170", "₺99.50". An unknown price is
  /// a dash.
  String price(int? kurus) {
    if (kurus == null) return '–';
    if (kurus == 0) return priceFree;
    return lira(kurus);
  }

  String lira(int kurus) {
    return NumberFormat.currency(
      locale: localeName,
      symbol: '₺',
      decimalDigits: kurus % 100 == 0 ? 0 : 2,
    ).format(kurus / 100);
  }

  /// Why [option] has no price. Null if it has one.
  String? noPriceReason(ParkingOption option) => switch (option) {
    ParkingOption(kurus: _?) => null,
    ParkingOption(detail: null) => priceNotLoaded,
    ParkingOption(:final carPark, openingStatus: OpeningStatus.closed)
        when carPark.isOnStreet =>
      priceNotNow,
    _ => priceUnknown,
  };

  /// From when until when it is closed, for example "23:00–08:00".
  String closedFrom(OpeningHours hours) =>
      '${timeOfDay(hours.closesAt)}–${timeOfDay(hours.opensAt)}';

  /// What a clock in Istanbul shows, for example "17:30".
  String clock(DateTime moment) => timeOfDay(timeOfDayInIstanbul(moment));

  /// A time of day like on a digital clock, for example "08:00".
  String timeOfDay(Duration sinceMidnight) {
    String twoDigits(int number) => '$number'.padLeft(2, '0');
    final minutes = sinceMidnight.inMinutes;
    return '${twoDigits(minutes ~/ Duration.minutesPerHour)}:'
        '${twoDigits(minutes % Duration.minutesPerHour)}';
  }

  /// Null for a type this app does not know.
  String? carParkType(CarParkType type) => switch (type) {
    .openAir => typeOpenAir,
    .covered => typeCovered,
    .onStreet => typeOnStreet,
    .other => null,
  };

  /// The number of free spaces in words.
  String freeSpacesOf(ParkingOption option) {
    return switch (option.freeSpaces?.count) {
      null => spacesUnknown,
      0 => spacesFull,
      final free => spacesOf(free, option.carPark.capacity),
    };
  }

  /// When the free spaces were counted, if the car park has stopped doing that.
  /// How old everything else is stands above the map.
  String? countedUntil(ParkingOption option, {required DateTime now}) {
    final time = option.known.countedUntil;
    return time == null ? null : spacesCounted(age(now.difference(time)));
  }

  /// The hours of [carPark] in words, or null if the source has none.
  String? hoursOf(CarPark carPark) {
    final hours = carPark.openingHours;
    if (hours == null) return carPark.workHours.nullIfEmpty;
    if (hours.isAllDay) return hoursAllDay;

    final text = '${timeOfDay(hours.opensAt)}–${timeOfDay(hours.closesAt)}';
    return carPark.isOnStreet ? hoursStaffed(text) : hoursOpen(text);
  }

  String destinationName(Destination destination, {required DateTime now}) {
    return switch (destination) {
      Place(:final name) => name,
      CurrentLocation() when destination.isOutdated(now: now) =>
        destinationNearMeOld,
      CurrentLocation(isApproximate: true) => destinationNearMeRoughly,
      CurrentLocation() => destinationNearMe,
      MapPoint() => destinationMapPoint,
    };
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
