import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/park_and_ride.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';
import 'package:ucuzpark/presentation/car_park/hours_bar.dart';
import 'package:ucuzpark/presentation/car_park/price_card.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/icon_text.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/design/texts.dart';
import 'package:ucuzpark/presentation/design/tiles.dart';
import 'package:ucuzpark/presentation/errors/error_message.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/parking/spaces_ring.dart';
import 'package:ucuzpark/presentation/parking/type_icon.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

/// Everything about one car park.
class const CarParkPage({
  required final CarParkState state,
  required final Visit visit,
  required final ValueChanged<Duration> onStayChanged,
  required final ValueChanged<CarPark> onDirections,
  required final ValueChanged<Uri> onLink,
  required final VoidCallback onRetry,
  super.key,
}) extends StatelessWidget {
  /// The terms of the discount for Park and Ride.
  static final Uri _parkAndRideTerms = Uri.https(
    'www.istanbulkart.istanbul',
    'kampanyalar/detay',
    {'id': '2609'},
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final option = switch (state) {
      CarParkLoaded(:final option) => option,
      CarParkLoading() || CarParkFailed() => null,
    };

    return SheetContent(
      title: option?.carPark.name ?? l10n.carParkTitle,
      size: .atLeastHalf,
      details: option == null ? null : _Place(option),
      footer: option == null
          ? null
          : MainButton(
              icon: .directions,
              text: l10n.carParkDirections,
              onTap: () => onDirections(option.carPark),
            ),
      slivers: [
        SliverList.list(
          children: switch (state) {
            CarParkLoading() => const [
              Skeleton(height: 250),
              Skeleton(height: 140),
            ],
            CarParkFailed(:final error) => [
              ErrorMessage(error, onRetry: onRetry),
            ],
            CarParkLoaded(:final option) => [
              PriceCard(
                option: option,
                visit: visit,
                onStayChanged: onStayChanged,
              ),
              for (final tile in _buildTiles(context, option))
                Padding(padding: const .only(top: 10), child: tile),
              const SizedBox(height: 16),
            ],
          },
        ),
      ],
    );
  }

  List<Widget> _buildTiles(BuildContext context, ParkingOption option) {
    final l10n = context.l10n;
    final ParkingOption(:detail, :hasParkAndRide, :normalKurus) = option;

    return [
      _SpacesTile(option),
      if (l10n.hoursOf(option.carPark) case final hours?)
        _HoursTile(option, visit, text: hours),
      if (hasParkAndRide && normalKurus != null && normalKurus > 0)
        _ParkAndRideTile(normalKurus),
      if (detail?.monthlyLira case final monthly?)
        _MonthlyTile(monthly, tariff: detail!.tariff),
      if (detail != null)
        Expandable(
          title: l10n.carParkTariff,
          child: _Tariff(address: detail.address, tariff: detail.tariff),
        ),
      if (hasParkAndRide)
        Expandable(
          title: l10n.parkAndRideHow,
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(l10n.parkAndRideBody),
              LinkButton(
                l10n.parkAndRideTerms,
                onTap: () => onLink(_parkAndRideTerms),
              ),
            ],
          ),
        ),
    ];
  }
}

/// How far away the car park is, if there is a destination, and its type.
class const _Place(final ParkingOption option) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppText.label.copyWith(color: context.colors.muted);
    final type = option.carPark.type;

    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        if (option.meters case final meters?)
          IconText(
            AppIcons.distance,
            l10n.carParkStraightLine(l10n.distance(meters)),
            style: style,
          ),
        if (l10n.carParkType(type) case final name?)
          IconText(type.icon, name, style: style),
      ],
    );
  }
}

class const _SpacesTile(final ParkingOption option) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final warning = context.colors.warning;
    final (fact, color) = switch (option) {
      ParkingOption(freeSpaces: null) => (l10n.spacesUnknown, null),
      ParkingOption(isFull: true) => (
        l10n.spacesFull,
        option.isAvailable ? null : warning,
      ),
      ParkingOption(hasFewSpaces: true) => (l10n.spacesFewLeft, warning),
      ParkingOption(isLater: true) => (l10n.spacesFreeNowLabel, null),
      _ => (l10n.spacesFreeLabel, null),
    };

    return FactTile(
      fact: Text(fact, style: TextStyle(color: color)),
      details: [
        l10n.spacesTotal(option.carPark.capacity),
        ?l10n.countedUntil(option, now: context.now),
      ].join(' · '),
      picture: SpacesRing(option, size: FactTile.pictureSize),
    );
  }
}

class const _HoursTile(
  final ParkingOption option,
  final Visit visit, {
  required final String text,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final hours = option.carPark.openingHours;
    final problem = AppText.label.copyWith(color: colors.warning);

    return Tile(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: 6,
          children: [
            Text(text, style: AppText.title),
            if (option.isClosed)
              IconText(
                AppIcons.lock,
                l10n.hoursClosedOnArrival,
                style: problem,
              ),
            if (option.closesTooEarly)
              IconText(
                AppIcons.warning,
                l10n.hoursClosesBefore,
                style: problem,
              ),
            if (option.isClosedInBetween && hours != null)
              IconText(
                AppIcons.night,
                l10n.hoursNoCar(l10n.closedFrom(hours)),
                style: AppText.label,
              ),
            if (option.openAfterLeaving case final left?
                when option.closesSoonAfter)
              IconText(
                AppIcons.clock,
                left.inMinutes == 0
                    ? l10n.hoursClosesWhen
                    : l10n.hoursClosesAfter(l10n.duration(left)),
                style: AppText.label,
              ),
            if (hours != null)
              Padding(
                padding: const .only(top: 6),
                child: HoursBar(
                  hours: hours,
                  arrival: visit.arrivalAt(context.now),
                  stay: visit.stay,
                  closedColor: option.isClosed || option.closesTooEarly
                      ? colors.warning
                      : option.isClosedInBetween
                      ? colors.accent.withValues(alpha: 0.45)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The price for those who go on by public transport.
class const _ParkAndRideTile(final int normalKurus) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final normal = l10n.price(normalKurus);

    return FactTile(
      fact: Text.rich(
        TextSpan(
          text: l10n.price(ParkAndRide.discounted(normalKurus)),
          children: [
            const TextSpan(text: '  '),
            TextSpan(
              text: normal,
              semanticsLabel: l10n.priceInsteadOf(normal),
              style: TextStyle(
                fontSize: 16,
                color: context.colors.muted,
                decoration: .lineThrough,
              ),
            ),
          ],
        ),
      ),
      details: l10n.parkAndRideTile,
      picture: const AppIcon(AppIcons.train, size: 34),
    );
  }
}

class const _MonthlyTile(final int lira, {required final String tariff})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return FactTile(
      fact: Text(l10n.lira(lira * 100)),
      details: switch (parseTariff(tariff).steps.lastOrNull) {
        final day? => l10n.monthlyTile((lira * 100 / day.kurus).ceil()),
        null => l10n.monthlyTileOnly,
      },
      picture: const AppIcon(AppIcons.calendar, size: 34),
    );
  }
}

/// The original tariff, in the words of the source.
class const _Tariff({
  required final String address,
  required final String tariff,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = splitTariff(tariff);

    return Column(
      crossAxisAlignment: .start,
      children: [
        if (address.isNotEmpty)
          Padding(padding: const .only(bottom: 8), child: Text(address)),
        if (entries.isEmpty)
          Text(l10n.carParkNoTariff)
        else ...[
          for (final (:label, :price) in entries)
            Padding(
              padding: const .symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text(label)),
                  const SizedBox(width: 16),
                  Text('$price ₺', style: AppText.label),
                ],
              ),
            ),
          const SizedBox(height: 4),
          SmallText(l10n.carParkTariffSource),
        ],
      ],
    );
  }
}
