import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/format.dart';

/// What a car park costs. Next to it, crossed out, the price without Park and
/// Ride, if the user saves something.
class const PriceText(
  final ParkingOption option, {
  required final double size,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ParkingOption(:kurus, :normalKurus) = option;
    final normal = normalKurus == null ? null : l10n.price(normalKurus);
    final reason = l10n.noPriceReason(option);

    return Semantics(
      label: reason,
      excludeSemantics: reason != null,
      child: Wrap(
        crossAxisAlignment: .end,
        spacing: 8,
        runSpacing: 2,
        children: [
          FittedBox(
            fit: .scaleDown,
            child: Text(
              l10n.price(kurus),
              maxLines: 1,
              style: AppText.price(
                // "Free" is a word, so it needs more room.
                kurus == 0 ? size * 0.75 : size,
              ),
            ),
          ),
          if (normal != null && kurus != normalKurus)
            Text(
              normal,
              semanticsLabel: l10n.priceInsteadOf(normal),
              style: AppText.price(size < 30 ? 15 : size * 0.45)
                  .copyWith(fontWeight: .w600, decoration: .lineThrough),
            ),
        ],
      ),
    );
  }
}
