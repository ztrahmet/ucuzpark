import 'package:flutter/material.dart';
import 'package:ucuzpark/domain/models/parking_option.dart';
import 'package:ucuzpark/domain/opening_hours.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';

class ParkingOptionCard extends StatelessWidget {
  const ParkingOptionCard({required this.option, super.key});

  final ParkingOption option;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final carPark = option.carPark;
    final kurus = option.kurus;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              switch (kurus) {
                final kurus? => l10n.price(kurus),
                null when option.detail == null => l10n.resultsPriceNotLoaded,
                null => l10n.resultsPriceUnknown,
              },
              style: theme.textTheme.titleLarge?.copyWith(
                color: kurus == null ? null : theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(carPark.name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.distance(option.meters)),
            Text(switch (option.freeSpaces) {
              null => l10n.resultsFreeSpacesUnknown,
              0 => l10n.resultsFull,
              final free => l10n.resultsFreeSpaces(free, carPark.capacity),
            }),
            switch (option.openingStatus) {
              OpeningStatus.closed => _Warning(
                l10n.resultsClosed(carPark.workHours),
              ),
              OpeningStatus.closesDuringStay => _Warning(
                l10n.resultsClosesEarly(carPark.workHours),
              ),
              OpeningStatus.open || null => const SizedBox.shrink(),
            },
          ],
        ),
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.schedule, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}
