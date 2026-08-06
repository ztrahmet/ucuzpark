import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/domain/models/parking_results.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/results/parking_option_card.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';
import 'package:ucuzpark/presentation/results/results_map.dart';
import 'package:ucuzpark/presentation/widgets/message_view.dart';

/// The car parks near a destination, cheapest first, as a list or on a map.
class ResultsPage extends StatefulWidget {
  const ResultsPage({required this.search, super.key});

  final ParkingSearch search;

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  bool _showMap = false;

  @override
  Widget build(BuildContext context) {
    final search = widget.search;

    return BlocProvider(
      create: (context) =>
          ResultsBloc(context.read(), search)..add(const ResultsRequested()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.destinationName(search.destination)),
          actions: [
            IconButton(
              onPressed: () => setState(() => _showMap = !_showMap),
              tooltip: _showMap
                  ? context.l10n.resultsShowList
                  : context.l10n.resultsShowMap,
              icon: Icon(_showMap ? Icons.list : Icons.map_outlined),
            ),
          ],
        ),
        body: BlocConsumer<ResultsBloc, ResultsState>(
          listenWhen: (previous, current) =>
              previous is ResultsLoaded && previous.isRefreshing,
          listener: (context, state) {
            if (state case ResultsLoaded(
              results: ParkingResults(error: != null),
            )) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.resultsRefreshFailed)),
              );
            }
          },
          builder: (context, state) => switch (state) {
            ResultsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            ResultsLoaded(results: ParkingResults(options: [])) =>
              _NothingNearby(search.radius),
            ResultsLoaded() when _showMap => ResultsMap(
              search: search,
              options: state.visibleOptions,
            ),
            ResultsLoaded() => _OptionList(search, state),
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
  const _OptionList(this.search, this.state);

  final ParkingSearch search;
  final ResultsLoaded state;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ResultsBloc>()..add(const ResultsRefreshed());
    // Keeps the refresh indicator visible until the new state is there.
    await bloc.stream.firstWhere(
      (state) => state is! ResultsLoaded || !state.isRefreshing,
      orElse: () => bloc.state,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = state.visibleOptions;

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        // Keeps the last card above the navigation bar of the phone.
        padding: const EdgeInsets.all(16).copyWith(
          bottom: 16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            l10n.resultsHeader(l10n.duration(search.stay)),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (state.unavailableCount > 0)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.resultsShowUnavailable(state.unavailableCount)),
              value: state.showUnavailable,
              onChanged: (show) => context.read<ResultsBloc>().add(
                ResultsUnavailableToggled(show: show),
              ),
            ),
          const SizedBox(height: 8),
          if (options.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                l10n.resultsAllUnavailable,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          for (final option in options)
            ParkingOptionCard(
              key: ValueKey(option.carPark.id),
              option: option,
              search: search,
            ),
        ],
      ),
    );
  }
}
