import 'package:flutter/material.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/app_routes.dart';
import 'package:ucuzpark/presentation/format.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.goTo(
          AppRoutes.carPark(option.carPark.id),
          SearchChoices.of(search),
        ),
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
              if (l10n.samePrice(option, search.visit.stay) case final text?)
                Text(text, style: theme.textTheme.bodySmall),
              Text(option.carPark.name, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(l10n.distance(option.meters)),
              Text(l10n.freeSpacesOf(option)),
              if (l10n.openingWarning(option) case final warning?)
                WarningText(warning, icon: Icons.schedule)
              else if (l10n.openingText(option) case final hours?)
                Text(hours),
            ],
          ),
        ),
      ),
    );
  }
}
