import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/app/app_router.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/widgets/section.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  Destination? _destination;
  Duration _stay = const Duration(hours: 2);
  SearchRadius _radius = SearchRadius.km1;

  Future<void> _chooseDestination() async {
    final chosen = await context.push<Destination>(AppRoutes.destination);
    if (chosen != null && mounted) setState(() => _destination = chosen);
  }

  void _showResults(Destination destination) {
    unawaited(
      context.push(
        AppRoutes.results,
        extra: ParkingSearch(
          destination: destination,
          stay: _stay,
          radius: _radius,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destination = _destination;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.about),
            tooltip: l10n.aboutTitle,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: destination == null
              ? null
              : () => _showResults(destination),
          child: Text(l10n.searchButton),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.searchIntroTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          _Label(l10n.searchDestinationLabel),
          _DestinationField(
            destination: destination,
            onTap: _chooseDestination,
          ),
          const SizedBox(height: 24),
          _Label(l10n.searchStayLabel),
          _StaySlider(
            stay: _stay,
            onChanged: (stay) => setState(() => _stay = stay),
          ),
          const SizedBox(height: 24),
          _Label(l10n.searchRadiusLabel),
          SegmentedButton(
            segments: [
              for (final radius in SearchRadius.values)
                ButtonSegment(
                  value: radius,
                  label: Text(l10n.distance(radius.meters)),
                ),
            ],
            selected: {_radius},
            onSelectionChanged: (selection) {
              setState(() => _radius = selection.single);
            },
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SectionTitle(text),
    );
  }
}

class _DestinationField extends StatelessWidget {
  const _DestinationField({required this.destination, required this.onTap});

  final Destination? destination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final area = switch (destination) {
      Place(:final area) when area.isNotEmpty => area,
      _ => null,
    };

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.search),
        title: Text(switch (destination) {
          final destination? => l10n.destinationName(destination),
          null => l10n.searchDestinationHint,
        }),
        subtitle: area == null ? null : Text(area),
        onTap: onTap,
      ),
    );
  }
}

class _StaySlider extends StatelessWidget {
  const _StaySlider({required this.stay, required this.onChanged});

  final Duration stay;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    const stays = ParkingSearch.stays;
    String text(double index) => context.l10n.duration(stays[index.round()]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.duration(stay),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Slider(
          value: stays.indexOf(stay).toDouble(),
          max: stays.length - 1,
          divisions: stays.length - 1,
          semanticFormatterCallback: text,
          onChanged: (index) => onChanged(stays[index.round()]),
        ),
      ],
    );
  }
}
