import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';

enum OpeningStatus {
  /// Open on arrival and until the stay ends.
  open,

  /// Open on arrival and when the stay ends, but closed in between.
  closedInBetween,

  /// Open on arrival, but closed when the stay ends.
  closesDuringStay,

  /// Closed on arrival.
  closed,
}

/// Daily opening hours in Istanbul time.
class const OpeningHours({
  /// Time from midnight until opening.
  required final Duration opensAt,

  /// Time from opening until closing. This may go past midnight.
  required final Duration openFor,
}) extends Equatable {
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

  /// Time from midnight until closing, on the same or the next day.
  Duration get closesAt => _wrapDay(opensAt + openFor);

  bool get isAllDay => openFor >= const Duration(days: 1);

  OpeningStatus statusFor({required DateTime arrival, required Duration stay}) {
    final left = _openAfter(arrival);
    if (left == null) return OpeningStatus.open;
    if (left <= Duration.zero) return OpeningStatus.closed;
    if (stay <= left) return OpeningStatus.open;
    return _openAfter(arrival.add(stay))! > Duration.zero
        ? OpeningStatus.closedInBetween
        : OpeningStatus.closesDuringStay;
  }

  /// How long it is still open when the user leaves. Null if it never closes,
  /// or is closed then or on arrival.
  Duration? openAfterLeaving({
    required DateTime arrival,
    required Duration stay,
  }) {
    return switch (statusFor(arrival: arrival, stay: stay)) {
      .open || .closedInBetween => _openAfter(arrival.add(stay)),
      .closesDuringStay || .closed => null,
    };
  }

  /// The time from [moment] until closing. Not positive while it is closed,
  /// and null if it never closes.
  Duration? _openAfter(DateTime moment) {
    if (isAllDay) return null;
    return openFor - _wrapDay(timeOfDayInIstanbul(moment) - opensAt);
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
