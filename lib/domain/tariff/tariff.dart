import 'package:equatable/equatable.dart';

/// What a stay of up to [maxMinutes] costs in total.
class PriceStep extends Equatable {
  const PriceStep({required this.maxMinutes, required this.kurus});

  final int maxMinutes;

  /// Prices are whole kuruş (1 lira = 100 kuruş), because doubles cannot store
  /// every decimal exactly.
  final int kurus;

  @override
  List<Object> get props => [maxMinutes, kurus];
}

/// The prices of a car park for cars. Prices for other vehicles are left out.
class Tariff extends Equatable {
  const Tariff({required this.steps, required this.fullDayKurus});

  /// Sorted from the shortest to the longest stay.
  final List<PriceStep> steps;

  /// The "Tam Gün" price, for stays longer than all [steps].
  final int? fullDayKurus;

  bool get hasPrices => steps.isNotEmpty || fullDayKurus != null;

  /// The total price of a [stay], or null if it is unknown.
  int? kurusFor(Duration stay, {required int freeMinutes}) {
    // Checked first: free minutes at a car park for buses do not help a car.
    if (!hasPrices) return null;
    if (stay <= Duration(minutes: freeMinutes)) return 0;

    for (final step in steps) {
      if (stay <= Duration(minutes: step.maxMinutes)) return step.kurus;
    }
    return fullDayKurus;
  }

  @override
  List<Object?> get props => [steps, fullDayKurus];
}
