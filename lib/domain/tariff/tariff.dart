import 'package:equatable/equatable.dart';

/// What a stay of up to [maxMinutes] costs in total.
class const PriceStep({
  required final int maxMinutes,

  /// Prices are whole kuruş (1 lira = 100 kuruş), because doubles cannot store
  /// every decimal exactly.
  required final int kurus,
}) extends Equatable {
  @override
  List<Object> get props => [maxMinutes, kurus];
}

/// The prices of a car park for cars. Prices for other vehicles are left out.
class const Tariff(
  /// Sorted from the shortest to the longest stay. Empty if there is no price.
  final List<PriceStep> steps,
) extends Equatable {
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

  /// The steps at which the price really changes, starting with the free
  /// minutes. Empty if there is no price.
  List<PriceStep> changes({required int freeMinutes}) {
    if (steps.isEmpty) return const [];
    return [
      if (freeMinutes > 0) PriceStep(maxMinutes: freeMinutes, kurus: 0),
      for (final (index, step) in steps.indexed)
        if (index == steps.length - 1 || steps[index + 1].kurus != step.kurus)
          step,
    ];
  }

  @override
  List<Object> get props => [steps];
}
