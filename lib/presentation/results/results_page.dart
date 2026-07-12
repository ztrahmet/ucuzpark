import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/results/parking_option_card.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';
import 'package:ucuzpark/presentation/widgets/message_view.dart';

/// The car parks near a destination, cheapest first.
class ResultsPage extends StatelessWidget {
  const ResultsPage({required this.search, super.key});

  final ParkingSearch search;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ResultsBloc(context.read(), search)..add(const ResultsRequested()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.destinationName(search.destination)),
        ),
        body: BlocBuilder<ResultsBloc, ResultsState>(
          builder: (context, state) => switch (state) {
            ResultsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ResultsLoaded(options: []) => _NothingNearby(search.radius),
            ResultsLoaded(:final options) => _OptionList(search, options),
            ResultsFailed(:final error) => ErrorView(
              error: error,
              onRetry: () {
                context.read<ResultsBloc>().add(const ResultsRequested());
              },
            ),
          },
        ),
      ),
    );
  }
}

class _NothingNearby extends StatelessWidget {
  const _NothingNearby(this.radius);

  final SearchRadius radius;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MessageView(
      icon: Icons.local_parking,
      title: l10n.resultsEmptyTitle,
      body: l10n.resultsEmptyBody(l10n.distance(radius.meters)),
      action: FilledButton(
        onPressed: context.pop,
        child: Text(l10n.resultsChangeSearch),
      ),
    );
  }
}

class _OptionList extends StatelessWidget {
  const _OptionList(this.search, this.options);

  final ParkingSearch search;
  final List<ParkingOption> options;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.resultsHeader(l10n.duration(search.stay)),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        for (final option in options)
          ParkingOptionCard(key: ValueKey(option.carPark.id), option: option),
      ],
    );
  }
}
