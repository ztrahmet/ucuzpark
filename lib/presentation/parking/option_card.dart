import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/park_and_ride.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/icon_text.dart';
import 'package:ucuzpark/presentation/design/morph.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/parking/car_park_card.dart';
import 'package:ucuzpark/presentation/parking/price_text.dart';
import 'package:ucuzpark/presentation/parking/spaces_ring.dart';
import 'package:ucuzpark/presentation/parking/type_icon.dart';

/// What helps to choose between car parks. The best one is large and gold.
class const OptionCard({
  required final ParkingOption option,
  required final bool isBest,
  required final VoidCallback onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = isBest
        ? colors.onAccent
        : option.isAvailable
        ? colors.ink
        : colors.muted;

    return Tappable(
      onTap: onTap,
      radius: isBest ? CarParkCard.radius : 12,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: isBest ? _BestCard(option) : _OtherCard(option),
      ),
    );
  }
}

class const _BestCard(final ParkingOption option) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ink = context.colors.onAccent;

    return Padding(
      padding: const .only(bottom: 6),
      child: CarParkCard(
        id: option.carPark.id,
        isMarked: true,
        padding: const .all(18),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  MorphPart(tag: PriceText, child: PriceText(option, size: 48)),
                  const SizedBox(height: 10),
                  _Name(option, style: AppText.onAccent.copyWith(fontSize: 17)),
                  const SizedBox(height: 4),
                  _Facts(option, muted: ink, warning: ink, isOnAccent: true),
                ],
              ),
            ),
            if (option.knowsSpaces) SpacesRing(option, size: 74, warning: ink),
          ],
        ),
      ),
    );
  }
}

class const _OtherCard(final ParkingOption option) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Warnings are only for car parks that the user could still choose.
    final warning = option.isAvailable ? colors.warning : colors.muted;

    return CarParkCard(
      id: option.carPark.id,
      isMarked: false,
      padding: .zero,
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const .symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: Row(
          spacing: 10,
          children: [
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(82),
              child: Align(
                alignment: .centerLeft,
                heightFactor: 1,
                child: MorphPart(
                  tag: PriceText,
                  child: PriceText(option, size: 24),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                spacing: 2,
                children: [
                  _Name(option, style: AppText.label),
                  _Facts(
                    option,
                    muted: colors.muted,
                    warning: warning,
                    isOnAccent: false,
                  ),
                ],
              ),
            ),
            if (option.knowsSpaces)
              SpacesRing(option, size: 46, warning: warning),
          ],
        ),
      ),
    );
  }
}

extension on ParkingOption {
  /// Whether its free spaces help to choose.
  bool get knowsSpaces => !isLater && freeSpaces != null;
}

class const _Name(final ParkingOption option, {required final TextStyle style})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      option.carPark.name,
      maxLines: 3,
      overflow: .ellipsis,
      style: style,
    );
  }
}

class const _Facts(
  final ParkingOption option, {
  required final Color muted,
  required final Color warning,

  /// Whether they are on the card of the best one.
  required final bool isOnAccent,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ParkingOption(:carPark, :isAvailable, :meters) = option;
    final hours = carPark.openingHours;
    final type = l10n.carParkType(carPark.type);
    final ink = DefaultTextStyle.of(context).style.color!;
    final normal = (isOnAccent ? AppText.onAccent : AppText.small).copyWith(
      color: muted,
    );
    final strong = normal.copyWith(color: ink, fontWeight: .w700);
    final problem = strong.copyWith(color: warning);

    final opening = switch (hours) {
      final hours? when option.isClosed => (
        AppIcons.lock,
        l10n.hoursOpensAt(l10n.timeOfDay(hours.opensAt)),
        strong,
      ),
      _ when !isAvailable => (AppIcons.warning, l10n.spacesFull, strong),
      final hours? when option.isClosedInBetween => (
        AppIcons.night,
        l10n.hoursClosedInBetween(l10n.closedFrom(hours)),
        strong,
      ),
      final hours? when option.closesTooEarly => (
        AppIcons.warning,
        l10n.hoursClosesAt(l10n.timeOfDay(hours.closesAt)),
        problem,
      ),
      // On-street parking has no gate, so its hours do not matter here.
      final hours? when !hours.isAllDay && !carPark.isOnStreet => (
        AppIcons.clock,
        l10n.hoursClosesAt(l10n.timeOfDay(hours.closesAt)),
        option.closesSoonAfter ? strong : normal,
      ),
      _ => null,
    };

    return Wrap(
      spacing: 12,
      runSpacing: 2,
      crossAxisAlignment: .center,
      children: [
        if (meters != null)
          IconText(AppIcons.distance, l10n.distance(meters), style: normal),
        if (type != null && isAvailable)
          IconText(carPark.type.icon, type, style: normal),
        if (option.hasParkAndRide && option.kurus != null && isAvailable)
          _ParkAndRideBadge(option, isOnAccent: isOnAccent),
        if (opening case (final icon, final text, final style))
          IconText(icon, text, style: style),
        if (option.hasFewSpaces && isAvailable)
          IconText(AppIcons.warning, l10n.spacesFewLeft, style: problem),
        if (l10n.noPriceReason(option) case final reason? when isAvailable)
          ExcludeSemantics(child: Text(reason, style: normal)),
        if (l10n.countedUntil(option, now: context.now) case final counted?
            when !option.isLater && isAvailable)
          IconText(AppIcons.clock, counted, style: normal),
      ],
    );
  }
}

class const _ParkAndRideBadge(
  final ParkingOption option, {
  required final bool isOnAccent,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = DefaultTextStyle.of(context).style.color!;
    final colors = context.colors;
    final isCounted = option.kurus != option.normalKurus;
    final half = ParkAndRide.discounted(option.normalKurus);

    return Container(
      padding: const .fromLTRB(7, 2, 9, 2),
      decoration: BoxDecoration(color: ink, borderRadius: .circular(20)),
      child: IconText(
        AppIcons.train,
        isCounted || half == 0
            ? l10n.parkAndRide
            : l10n.parkAndRidePrice(l10n.price(half)),
        style: AppText.onAccent.copyWith(
          fontSize: 14,
          color: isOnAccent ? colors.accent : colors.surface,
        ),
      ),
    );
  }
}
