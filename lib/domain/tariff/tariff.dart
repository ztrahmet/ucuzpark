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
  const Tariff(this.steps);

  /// Sorted from the shortest to the longest stay. Empty if there is no price.
  final List<PriceStep> steps;

  /// The total price of a [stay], with the longest stay that costs the same.
  /// Null if the price is unknown.
  PriceStep? priceFor(Duration stay, {required int freeMinutes}) {
    // Checked first: free minutes at a car park for buses do not help a car.
    if (steps.isEmpty) return null;
    if (stay <= Duration(minutes: freeMinutes)) {
      return PriceStep(maxMinutes: freeMinutes, kurus: 0);
    }

    final longEnough = steps.skipWhile(
      (step) => stay > Duration(minutes: step.maxMinutes),
    );
    final kurus = longEnough.firstOrNull?.kurus;
    return longEnough.takeWhile((step) => step.kurus == kurus).lastOrNull;
  }

  @override
  List<Object> get props => [steps];
}
