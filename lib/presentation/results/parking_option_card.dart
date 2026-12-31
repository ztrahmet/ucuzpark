import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/app/app_routes.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/results/results_bloc.dart';
import 'package:ucuzpark/presentation/widgets/warning_text.dart';

/// The most important facts about a car park. Tapping it shows the rest.
class ParkingOptionCard extends StatelessWidget {
  const ParkingOptionCard({
    required this.option,
    required this.search,
    super.key,
  });

  final ParkingOption option;
  final ParkingSearch search;

  Future<void> _open(BuildContext context) async {
    await context.push<void>(AppRoutes.carParkFor(option.carPark.id, search));
    // The other page may have loaded newer data.
    if (context.mounted) {
      context.read<ResultsBloc>().add(const ResultsRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.priceOf(option),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: option.kurus == null
                      ? null
                      : theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(option.carPark.name, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(l10n.distance(option.meters)),
              Text(l10n.freeSpacesOf(option)),
              if (l10n.openingWarning(option) case final warning?)
                WarningText(warning, icon: Icons.schedule),
            ],
          ),
        ),
      ),
    );
  }
}
