import 'package:equatable/equatable.dart';
import 'package:ucuzpark/domain/loaded.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/car_park_detail.dart';
import 'package:ucuzpark/domain/models/free_spaces.dart';

/// A car park in the list of the source. The number of free spaces is 1 when
/// the source has no data.
typedef ListedCarPark = ({CarPark carPark, int freeSpaces});

/// The answer of the source for a single car park. The free spaces are null if
/// they were never measured, which is not the same as 0 (full).
typedef DetailAnswer = ({CarParkDetail detail, FreeSpaces? freeSpaces});

/// Everything the app knows about a car park, from the list and its detail.
class const KnownCarPark({
  required final CarPark carPark,

  /// When the list was loaded that contained this car park.
  required final DateTime listedAt,

  /// Null if it has not been loaded yet.
  final Loaded<CarParkDetail>? detail,

  /// The number that was loaded last, from the list or the detail. Null if it
  /// is unknown.
  final FreeSpaces? freeSpaces,
}) extends Equatable {
  /// Prices rarely change.
  static const _detailLifetime = Duration(hours: 24);

  /// The same car park after a new list was loaded.
  KnownCarPark withListed(Loaded<ListedCarPark> listed) {
    final (:data, :loadedAt) = listed;
    // A single free space is only real if the source counts them here.
    final isUnknown =
        data.freeSpaces == 1 && !(detail?.data.isMeasured ?? false);

    // The list does not say how old its number is. If the car park had stopped
    // counting, the same number is still the old one.
    final isSame = data.freeSpaces == freeSpaces?.count;
    final measuredAt = (isSame ? countedUntil : null) ?? loadedAt;

    return KnownCarPark(
      carPark: data.carPark,
      listedAt: loadedAt,
      detail: detail,
      freeSpaces: isUnknown
          ? null
          : FreeSpaces(data.freeSpaces, measuredAt: measuredAt),
    );
  }

  /// The same car park after its detail was loaded.
  KnownCarPark withDetail(Loaded<DetailAnswer> answer) {
    return KnownCarPark(
      carPark: carPark,
      listedAt: listedAt,
      detail: (data: answer.data.detail, loadedAt: answer.loadedAt),
      freeSpaces: answer.data.freeSpaces,
    );
  }

  /// When the free spaces were counted, if the car park had stopped counting
  /// before its data was loaded. Null if they are as new as the other data.
  DateTime? get countedUntil {
    final (loadedAt, measuredAt) = (detail?.loadedAt, freeSpaces?.measuredAt);
    return loadedAt != null &&
            measuredAt != null &&
            loadedAt.difference(measuredAt) > FreeSpaces.maxAge
        ? measuredAt
        : null;
  }

  bool needsDetail({required DateTime now}) {
    final loadedAt = detail?.loadedAt;
    return loadedAt == null || !loadedAt.isRecent(_detailLifetime, now: now);
  }

  /// When the data was loaded. If the price is out of date, the time of that.
  DateTime dataFrom({required DateTime now}) {
    final priceFrom = detail?.loadedAt;
    return priceFrom != null &&
            priceFrom.isBefore(listedAt) &&
            needsDetail(now: now)
        ? priceFrom
        : listedAt;
  }

  @override
  List<Object?> get props => [carPark, listedAt, detail, freeSpaces];
}
