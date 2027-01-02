/// "Park Et Devam Et": a driver who goes on by public transport pays half.
///
/// The terms are those of campaign 2609 on istanbulkart.istanbul, which names
/// the car parks. If they change, change them here.
abstract final class ParkAndRide {
  /// Bostancı Sahil, which only the Park and Ride service knows.
  static const _bostanci = 1001512;

  static const Set<int> _carParks = {
    1487, 1591, 1751, 1879, 1958, 1988, 2175, 2307, 2345, 2808, 2824, //
    2916, 2960, 2994, 3030, 3063, 3401, 3404, 3406, 3445, _bostanci,
  };

  /// The last day is 31 December 2027, in Istanbul time.
  static final _end = DateTime.utc(2027, 12, 31, 21);

  /// Whether the car park with this [carParkId] has the discount at [time].
  static bool isOffered(int carParkId, {required DateTime time}) {
    return _carParks.contains(carParkId) && time.isBefore(_end);
  }

  static int? discounted(int? kurus) => kurus == null ? null : kurus ~/ 2;
}
