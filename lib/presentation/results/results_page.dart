import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/loading.dart';
import 'package:ucuzpark/presentation/design/texts.dart';
import 'package:ucuzpark/presentation/errors/error_message.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/now.dart';
import 'package:ucuzpark/presentation/parking/option_card.dart';
import 'package:ucuzpark/presentation/results/results_cubit.dart';
import 'package:ucuzpark/presentation/results/time_chooser.dart';
import 'package:ucuzpark/presentation/sheet/sheet_content.dart';

/// The car parks near a destination, best first.
class const ResultsPage({
  required final ParkingSearch search,
  required final ResultsState state,
  required final ValueChanged<Visit> onVisitChanged,
  required final ValueChanged<ResultOrder> onOrderChanged,
  required final ValueChanged<int> onChosen,
  required final VoidCallback onRetry,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SheetContent(
      title: l10n.destinationName(search.destination, now: context.now),
      size: .resizable,
      header: TimeChooser(visit: search.visit, onChanged: onVisitChanged),
      slivers: [
        switch (state) {
          ResultsLoading() => SliverToBoxAdapter(
            child: Semantics(
              label: l10n.loading,
              child: const Column(
                children: [
                  SizedBox(height: 8),
                  Skeleton(height: 120),
                  Skeleton(height: 64),
                  Skeleton(height: 64),
                ],
              ),
            ),
          ),
          ResultsFailed(:final error) => SliverToBoxAdapter(
            child: ErrorMessage(error, onRetry: onRetry),
          ),
          ResultsLoaded(:final options) => SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(child: _buildTop(context, options)),
              SliverList.builder(
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options[index];
                  return OptionCard(
                    key: ValueKey(option.carPark.id),
                    option: option,
                    isBest: index == 0 && option.isAvailable,
                    onTap: () => onChosen(option.carPark.id),
                  );
                },
              ),
            ],
          ),
        },
      ],
    );
  }

  Widget _buildTop(BuildContext context, List<ParkingOption> options) {
    final l10n = context.l10n;
    final outside = options
        .where((option) => option.meters! > search.radiusInMeters)
        .firstOrNull;

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const SizedBox(height: 8),
        ChoiceBar(
          values: ResultOrder.values,
          value: search.order,
          text: (order) => switch (order) {
            .cheapest => l10n.orderCheapest,
            .nearest => l10n.orderNearest,
          },
          onChanged: onOrderChanged,
        ),
        const SizedBox(height: 12),
        if (outside != null)
          Padding(
            padding: const .fromLTRB(4, 0, 4, 12),
            child: SmallText(
              l10n.resultsNoneInside(
                l10n.distance(search.radiusInMeters),
                l10n.distance(outside.meters!),
              ),
            ),
          ),
      ],
    );
  }
}
