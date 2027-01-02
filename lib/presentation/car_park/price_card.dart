import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/tariff/tariff.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/morph.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/parking/car_park_card.dart';
import 'package:ucuzpark/presentation/parking/price_text.dart';

/// What the visit costs, and what longer and shorter ones would cost.
class const PriceCard({
  required final ParkingOption option,
  required final Visit visit,
  required final ValueChanged<Duration> onStayChanged,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final now = context.now;
    final arrival = visit.arrivalAt(now);
    final from = visit.isLater(now) ? l10n.clock(arrival) : l10n.timeNow;
    final to = l10n.clock(arrival.add(visit.stay));
    final details =
        l10n.noPriceReason(option) ??
        switch (option.longestStay) {
          final longest? => l10n.priceSameUpTo(l10n.duration(longest)),
          null => l10n.duration(visit.stay),
        };

    return DefaultTextStyle.merge(
      style: AppText.onAccent.copyWith(color: colors.onAccent),
      child: CarParkCard(
        id: option.carPark.id,
        isMarked: true,
        padding: const .fromLTRB(18, 18, 18, 12),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Wrap(
              alignment: .spaceBetween,
              crossAxisAlignment: .center,
              spacing: 12,
              runSpacing: 8,
              children: [
                MorphPart(tag: PriceText, child: PriceText(option, size: 54)),
                Column(
                  crossAxisAlignment: .end,
                  children: [Text('$from – $to'), Text(details)],
                ),
              ],
            ),
            if (option.priceSteps.isNotEmpty) ...[
              const SizedBox(height: 14),
              _Steps(
                option.priceSteps,
                stay: option.kurus == null ? null : visit.stay,
                onStayChanged: onStayChanged,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The tariff as stairs. The step of the visit is black.
class const _Steps(
  final List<PriceStep> steps, {

  /// Null if there is no price for it.
  required final Duration? stay,

  required final ValueChanged<Duration> onStayChanged,
}) extends StatelessWidget {
  static const double _height = 82;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final highest = steps.map((step) => step.kurus).reduce(max);
    final stay = this.stay;
    final chosen = stay == null
        ? -1
        : steps.indexWhere((step) => stay.inMinutes <= step.maxMinutes);

    return LayoutBuilder(
      builder: (context, constraints) {
        // With many steps, only some of them have room for a text.
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final perText = (46 * scale * steps.length / constraints.maxWidth)
            .ceil();

        return Row(
          crossAxisAlignment: .end,
          children: [
            for (final (index, step) in steps.indexed)
              Expanded(
                child: Tappable(
                  onTap: switch (_longestStayWithin(step)) {
                    final stay? => () => onStayChanged(stay),
                    null => null,
                  },
                  isSelected: index == chosen,
                  label: l10n.priceForStay(
                    l10n.duration(Duration(minutes: step.maxMinutes)),
                    l10n.price(step.kurus),
                  ),
                  radius: 8,
                  child: _Step(
                    price: step.kurus == 0
                        ? l10n.priceFree
                        : l10n.lira(step.kurus).replaceAll('₺', ''),
                    time: l10n.duration(Duration(minutes: step.maxMinutes)),
                    height: max(5, step.kurus / max(1, highest) * _height),
                    isChosen: index == chosen,
                    hasText:
                        index == chosen ||
                        (index % perText == 0 &&
                            (chosen < 0 || (index - chosen).abs() >= perText)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Null if the step is shorter than every stay, such as 10 free minutes.
  static Duration? _longestStayWithin(PriceStep step) {
    return Visit.stays
        .where((stay) => stay.inMinutes <= step.maxMinutes)
        .lastOrNull;
  }
}

class const _Step({
  required final String price,
  required final String time,
  required final double height,
  required final bool isChosen,
  required final bool hasText,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = context.colors.onAccent;
    Widget text(String text) => SizedBox(
      height: MediaQuery.textScalerOf(context).scale(20),
      child: hasText
          ? OverflowBox(
              maxWidth: double.infinity,
              child: Text(
                text,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isChosen ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            )
          : null,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Column(
        mainAxisSize: .min,
        mainAxisAlignment: .end,
        children: [
          text(price),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: height,
            margin: const .fromLTRB(2, 2, 2, 4),
            decoration: BoxDecoration(
              color: isChosen ? color : color.withValues(alpha: 0.2),
              borderRadius: .circular(8),
            ),
          ),
          text(time),
        ],
      ),
    );
  }
}
