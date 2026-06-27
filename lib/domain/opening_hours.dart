import 'package:equatable/equatable.dart';

enum OpeningStatus {
  /// Open on arrival and until the stay ends.
  open,

  /// Open on arrival, but closes before the stay ends.
  closesDuringStay,

  /// Closed on arrival.
  closed,
}

/// Daily opening hours in Istanbul time.
class OpeningHours extends Equatable {
  const OpeningHours({required this.opensAt, required this.openFor});

  static const allDay = OpeningHours(
    opensAt: Duration.zero,
    openFor: Duration(days: 1),
  );

  /// Reads "24 Saat" or "08:00-23:00". Returns null for any other text.
  static OpeningHours? tryParse(String text) {
    if (text.trim().toLowerCase() == '24 saat') return allDay;

    final match = _range.firstMatch(text.trim());
    if (match == null) return null;

    final opensAt = _timeOfDay(match[1]!, match[2]!);
    final closesAt = _timeOfDay(match[3]!, match[4]!);
    final openFor = _wrapDay(closesAt - opensAt);
    return OpeningHours(
      opensAt: opensAt,
      // The same time twice means that it never closes.
      openFor: openFor == Duration.zero ? const Duration(days: 1) : openFor,
    );
  }

  static final _range = RegExp(
    r'^([01]?\d|2[0-4]):([0-5]\d)\s*-\s*([01]?\d|2[0-4]):([0-5]\d)$',
  );

  /// Turkey has been on UTC+3 all year round since 2016.
  static const _istanbulOffset = Duration(hours: 3);

  /// Time from midnight until opening.
  final Duration opensAt;

  /// Time from opening until closing. This may go past midnight.
  final Duration openFor;

  OpeningStatus statusFor({required DateTime arrival, required Duration stay}) {
    if (openFor >= const Duration(days: 1)) return OpeningStatus.open;

    final sinceMidnight = _wrapDay(
      Duration(microseconds: arrival.microsecondsSinceEpoch) + _istanbulOffset,
    );
    final sinceOpening = _wrapDay(sinceMidnight - opensAt);

    if (sinceOpening >= openFor) return OpeningStatus.closed;
    if (sinceOpening + stay > openFor) return OpeningStatus.closesDuringStay;
    return OpeningStatus.open;
  }

  static Duration _timeOfDay(String hours, String minutes) {
    return Duration(hours: int.parse(hours), minutes: int.parse(minutes));
  }

  /// Moves a time into the range from 0 to 24 hours.
  static Duration _wrapDay(Duration time) {
    return Duration(
      microseconds: time.inMicroseconds % Duration.microsecondsPerDay,
    );
  }

  @override
  List<Object> get props => [opensAt, openFor];
}
