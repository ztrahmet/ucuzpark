import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/app_routes.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/results/parking_option_card.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';
import 'package:ucuzpark/presentation/results/results_map.dart';
import 'package:ucuzpark/presentation/search/search_controls.dart';
import 'package:ucuzpark/presentation/widgets/error_view.dart';
import 'package:ucuzpark/presentation/widgets/loading_view.dart';
import 'package:ucuzpark/presentation/widgets/message_view.dart';
import 'package:ucuzpark/presentation/widgets/progress_line.dart';
import 'package:ucuzpark/presentation/widgets/return_listener.dart';
import 'package:ucuzpark/presentation/widgets/warning_text.dart';

/// The car parks near a destination, cheapest first, as a list or on a map.
class ResultsPage extends StatefulWidget {
  const ResultsPage({required this.search, super.key});

  final ParkingSearch search;

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  late final ResultsBloc _bloc = ResultsBloc(context.read(), widget.search);

  bool _showMap = false;

  @override
  void initState() {
    super.initState();
    _bloc.add(const ResultsRequested());
  }

  @override
  void didUpdateWidget(ResultsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.search != widget.search) {
      _bloc.add(ResultsSearchChanged(widget.search));
    }
  }

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  /// The results behind the controls follow every change.
  Future<void> _changeSearch() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      barrierColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SearchControls(
            choices: SearchChoices.of(widget.search),
            onChanged: (choices) => context.goTo(AppRoutes.results, choices),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final search = widget.search;

    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<ResultsBloc, ResultsState>(
        builder: (context, state) => ReturnListener(
          onReturn: () => _bloc.add(const ResultsRequested()),
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.destinationName(search.destination)),
              actions: [
                IconButton(
                  onPressed: _changeSearch,
                  tooltip: l10n.resultsChangeSearch,
                  icon: const Icon(Icons.tune),
                ),
                IconButton(
                  onPressed: () => setState(() => _showMap = !_showMap),
                  tooltip: _showMap
                      ? l10n.resultsShowList
                      : l10n.resultsShowMap,
                  icon: Icon(_showMap ? Icons.list : Icons.map_outlined),
                ),
              ],
              bottom: ProgressLine(
                isVisible: state is ResultsLoaded && state.isRefreshing,
              ),
            ),
            body: switch (state) {
              ResultsLoading() => const LoadingView(),
              ResultsLoaded(options: []) => _NothingNearby(
                search.radiusInMeters,
                onChangeSearch: _changeSearch,
              ),
              ResultsLoaded() when _showMap => _OptionMap(search, state),
              ResultsLoaded() => _OptionList(search, state),
              ResultsFailed(:final error) => ErrorView(
                error: error,
                onRetry: () => _bloc.add(const ResultsRequested()),
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _NothingNearby extends StatelessWidget {
  const _NothingNearby(this.radiusInMeters, {required this.onChangeSearch});

  final int radiusInMeters;
  final VoidCallback onChangeSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MessageView(
      icon: Icons.local_parking,
      title: l10n.resultsEmptyTitle,
      body: l10n.resultsEmptyBody(l10n.distance(radiusInMeters)),
      action: FilledButton(
        onPressed: onChangeSearch,
        child: Text(l10n.resultsChangeSearch),
      ),
    );
  }
}

/// What the user should know about the results. Empty if they are as expected.
class _Notices extends StatelessWidget {
  const _Notices(this.search, this.state);

  final ParkingSearch search;
  final ResultsLoaded state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final radius = search.radiusInMeters;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SavedDataNotice(state),
        if (state.options.every((option) => option.meters > radius))
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: WarningText(
              l10n.resultsNearestOnly(l10n.distance(radius)),
              icon: Icons.info_outline,
            ),
          ),
      ],
    );
  }
}

/// Says why the results are not the latest ones. Empty if they are.
class _SavedDataNotice extends StatelessWidget {
  const _SavedDataNotice(this.state);

  final ResultsLoaded state;

  @override
  Widget build(BuildContext context) {
    final error = state.error;
    if (error == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(8),
      child: ErrorCard(
        error: error,
        dataFrom: state.dataFrom,
        isDataOutdated: state.options.any(
          (option) => option.areFreeSpacesOutdated,
        ),
        onRetry: state.isRefreshing
            ? null
            : () => context.read<ResultsBloc>().add(
                const ResultsRequested(refresh: true),
              ),
      ),
    );
  }
}

class _OptionMap extends StatelessWidget {
  const _OptionMap(this.search, this.state);

  final ParkingSearch search;
  final ResultsLoaded state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          // Leaves room for the map, even with very large text.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight / 2),
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(child: _Notices(search, state)),
            ),
          ),
          Expanded(
            child: ResultsMap(search: search, options: state.visibleOptions),
          ),
        ],
      ),
    );
  }
}

class _OptionList extends StatelessWidget {
  const _OptionList(this.search, this.state);

  final ParkingSearch search;
  final ResultsLoaded state;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ResultsBloc>()
      ..add(const ResultsRequested(refresh: true));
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
    final now = DateTime.now();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          // Keeps the last card above the navigation bar of the phone.
          padding: const EdgeInsets.all(16)
              .copyWith(bottom: 16 + MediaQuery.paddingOf(context).bottom),
          children: [
            _Notices(search, state),
            Text(
              search.visit.isLater(now)
                  ? l10n.resultsHeaderLater(
                      l10n.arrival(search.visit, now: now),
                      l10n.duration(search.visit.stay),
                    )
                  : l10n.resultsHeader(l10n.duration(search.visit.stay)),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (state.unavailableCount > 0)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.resultsShowUnavailable(state.unavailableCount),
                ),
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
      ),
    );
  }
}
