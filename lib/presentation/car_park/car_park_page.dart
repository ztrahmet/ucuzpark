import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/data/links/link_opener.dart';
import 'package:ucuzpark/domain/models/car_park.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/domain/tariff/tariff_parser.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/car_park/car_park_cubit.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/widgets/error_view.dart';
import 'package:ucuzpark/presentation/widgets/loading_view.dart';
import 'package:ucuzpark/presentation/widgets/progress_line.dart';
import 'package:ucuzpark/presentation/widgets/return_listener.dart';
import 'package:ucuzpark/presentation/widgets/section.dart';
import 'package:ucuzpark/presentation/widgets/warning_text.dart';

/// Everything about one car park.
class CarParkPage extends StatelessWidget {
  const CarParkPage({required this.carParkId, required this.search, super.key});

  final int carParkId;
  final ParkingSearch search;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = CarParkCubit(
          context.read(),
          carParkId: carParkId,
          search: search,
        );
        unawaited(cubit.load());
        return cubit;
      },
      child: BlocBuilder<CarParkCubit, CarParkState>(
        builder: (context, state) => ReturnListener(
          onReturn: context.read<CarParkCubit>().load,
          child: Scaffold(
            appBar: AppBar(
              title: Text(context.l10n.carParkTitle),
              bottom: ProgressLine(
                isVisible: state is CarParkLoaded && state.isRefreshing,
              ),
            ),
            body: switch (state) {
              CarParkLoading() => const LoadingView(),
              CarParkLoaded() => _CarParkBody(state, search.visit),
              CarParkFailed(:final error) => ErrorView(
                error: error,
                onRetry: context.read<CarParkCubit>().load,
              ),
            },
            bottomNavigationBar: switch (state) {
              CarParkLoaded(:final option) => _DirectionsButton(option.carPark),
              CarParkLoading() || CarParkFailed() => null,
            },
          ),
        ),
      ),
    );
  }
}

class _DirectionsButton extends StatelessWidget {
  const _DirectionsButton(this.carPark);

  final CarPark carPark;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failedMessage = context.l10n.carParkNoMapsApp;

    final isOpen = await context.read<LinkOpener>().openDirections(
      carPark.location,
      name: carPark.name,
    );
    if (!isOpen) {
      messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton.icon(
        onPressed: () => _open(context),
        icon: const Icon(Icons.directions),
        label: Text(context.l10n.carParkDirections),
      ),
    );
  }
}

class _CarParkBody extends StatelessWidget {
  const _CarParkBody(this.state, this.visit);

  final CarParkLoaded state;
  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final texts = Theme.of(context).textTheme;
    final option = state.option;
    final carPark = option.carPark;
    final detail = option.detail;
    final now = DateTime.now();
    final type = l10n.carParkType(carPark.type);
    final hours = carPark.openingHours;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(carPark.name, style: texts.headlineSmall),
          if (type != null) Text(type),
          const SizedBox(height: 16),
          Text(
            l10n.priceOf(option),
            style: texts.displaySmall?.copyWith(
              color: option.kurus == null
                  ? null
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
          Text(
            visit.isLater(now)
                ? l10n.carParkEstimateLater(
                    l10n.arrival(visit, now: now),
                    l10n.duration(visit.stay),
                  )
                : l10n.carParkEstimate(l10n.duration(visit.stay)),
          ),
          if (l10n.samePrice(option, visit.stay) case final text?) Text(text),
          if (carPark.freeMinutes > 0 && option.kurus != null)
            Text(l10n.carParkFreeMinutes(carPark.freeMinutes)),
          if (state.error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ErrorCard(
                error: error,
                dataFrom: option.dataFrom,
                // The section about free spaces says so already.
                isDataOutdated: false,
                onRetry: context.read<CarParkCubit>().load,
              ),
            ),
          Section(
            title: l10n.carParkFreeSpaces,
            children: [
              Text(l10n.freeSpacesOf(option)),
              if (option.freeSpaces case final freeSpaces?)
                Text(
                  l10n.carParkUpdatedAt(
                    l10n.istanbulTime(freeSpaces.measuredAt),
                  ),
                  style: texts.bodySmall,
                ),
              if (visit.isLater(now) && option.freeSpaces != null)
                WarningText(l10n.carParkFreeSpacesLater)
              else if (option.areFreeSpacesOutdated)
                WarningText(l10n.carParkOutdated),
            ],
          ),
          Section(
            title: l10n.carParkHours,
            children: [
              Text(
                hours == OpeningHours.allDay
                    ? l10n.carParkOpenAllDay
                    : carPark.workHours,
              ),
              if (l10n.openingWarning(option) case final warning?)
                WarningText(warning, icon: Icons.schedule),
            ],
          ),
          if (detail != null && detail.address.isNotEmpty)
            Section(
              title: l10n.carParkAddress,
              children: [Text(detail.address)],
            ),
          Section(
            title: l10n.carParkDistance,
            children: [
              Text(l10n.carParkStraightLine(l10n.distance(option.meters))),
            ],
          ),
          if (detail != null)
            Section(
              title: l10n.carParkTariff,
              children: [_TariffTable(detail.tariff)],
            ),
        ],
      ),
    );
  }
}

/// The original tariff, in the words of the source.
class _TariffTable extends StatelessWidget {
  const _TariffTable(this.tariff);

  final String tariff;

  @override
  Widget build(BuildContext context) {
    final entries = splitTariff(tariff);
    if (entries.isEmpty) return Text(context.l10n.carParkNoTariff);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.carParkTariffSource,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final (:label, :price) in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text(label)),
                const SizedBox(width: 16),
                Text('$price ₺'),
              ],
            ),
          ),
      ],
    );
  }
}
