import 'package:intl/intl.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/visit.dart';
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

  /// Rounds to 10 m, or to 0.1 km from 1 km on.
  String distance(num meters) {
    final rounded = (meters / 10).round() * 10;
    if (rounded < 1000) return distanceMeters(rounded);
    return distanceKilometers((meters / 100).round() / 10);
  }

  /// Shows kuruş only when there are any: "₺170", "₺99.50".
  String price(int kurus) {
    if (kurus == 0) return resultsFree;
    return NumberFormat.currency(
      locale: localeName,
      symbol: '₺',
      decimalDigits: kurus % 100 == 0 ? 0 : 2,
    ).format(kurus / 100);
  }

  /// The price of [option], or why there is none.
  String priceOf(ParkingOption option) => switch (option) {
    ParkingOption(:final kurus?) => price(kurus),
    ParkingOption(detail: null) => resultsPriceNotLoaded,
    _ => resultsPriceUnknown,
  };

  /// The longest stay that costs the same as [stay]. Null if there is no longer
  /// one.
  String? samePrice(ParkingOption option, Duration stay) {
    final longest = option.price?.maxMinutes ?? 0;
    if (longest <= stay.inMinutes) return null;
    return resultsSamePrice(duration(Duration(minutes: longest)));
  }

  /// Shows a moment as date and time in Istanbul.
  String istanbulTime(DateTime moment) {
    return DateFormat.MMMd(localeName).add_Hm().format(toIstanbulClock(moment));
  }

  /// Like [istanbulTime], but with "Today" or "Tomorrow" where possible.
  String dayAndTime(DateTime moment, {required DateTime now}) {
    final time = DateFormat.Hm(localeName).format(toIstanbulClock(moment));
    final sinceMidnight = timeOfDayInIstanbul(now);
    return switch ((moment.difference(now) + sinceMidnight).inDays) {
      0 => timeToday(time),
      1 => timeTomorrow(time),
      _ => istanbulTime(moment),
    };
  }

  /// When [visit] starts, for example "Now".
  String arrival(Visit visit, {required DateTime now}) {
    if (!visit.isLater(now)) return searchArriveNow;
    return dayAndTime(visit.arrivalAt(now), now: now);
  }

  /// Null for a type this app does not know.
  String? carParkType(CarParkType type) => switch (type) {
    CarParkType.openAir => carParkTypeOpenAir,
    CarParkType.covered => carParkTypeCovered,
    CarParkType.onStreet => carParkTypeOnStreet,
    CarParkType.other => null,
  };

  /// The number of free spaces in words.
  String freeSpacesOf(ParkingOption option) {
    final free = option.freeSpaces?.count;
    return switch (free) {
      null => resultsFreeSpacesUnknown,
      0 => resultsFull,
      _ => resultsFreeSpaces(free, option.carPark.capacity),
    };
  }

  /// A warning if [option] is not open for the whole stay, otherwise null.
  String? openingWarning(ParkingOption option) {
    final hours = option.carPark.workHours;
    final isOnStreet = option.carPark.isOnStreet;
    return switch (option.openingStatus) {
      OpeningStatus.closed when isOnStreet => resultsOnStreetOutsideHours(
        hours,
      ),
      OpeningStatus.closed => resultsClosed(hours),
      OpeningStatus.closesDuringStay when isOnStreet =>
        resultsOnStreetEndsEarly(hours),
      OpeningStatus.closesDuringStay => resultsClosesEarly(hours),
      OpeningStatus.open || null => null,
    };
  }

  /// Until when [option] is open, for one that has no [openingWarning]. Null if
  /// nothing is known.
  String? openingText(ParkingOption option) {
    final hours = option.carPark.openingHours;
    if (hours == OpeningHours.allDay) return carParkOpenAllDay;
    if (hours == null) return option.carPark.workHours.nullIfEmpty;

    final midnight = DateTime.utc(2000);
    final closesAt = DateFormat.Hm(localeName)
        .format(midnight.add(hours.closesAt));
    return resultsOpenUntil(closesAt);
  }

  String destinationName(Destination destination) => switch (destination) {
    Place(:final name) => name,
    CurrentLocation() => destinationCurrentLocation,
    MapPoint() => destinationMapPoint,
  };
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
