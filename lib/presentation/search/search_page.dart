import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ucuzpark/app/app_routes.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/widgets/return_listener.dart';
import 'package:ucuzpark/presentation/widgets/section.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({this.destination, super.key});

  /// Null until the user has chosen one.
  final Destination? destination;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> with RestorationMixin {
  final RestorableInt _stayInMinutes = RestorableInt(
    const Duration(hours: 2).inMinutes,
  );
  final RestorableEnum<SearchRadius> _radius = RestorableEnum(
    SearchRadius.km1,
    values: SearchRadius.values,
  );

  Duration get _stay => Duration(minutes: _stayInMinutes.value);

  /// Forgets the location of the phone after a while, because the phone has
  /// probably moved.
  Destination? get _destination => switch (widget.destination) {
    CurrentLocation(:final isOutdated) when isOutdated(now: DateTime.now()) =>
      null,
    final destination => destination,
  };

  @override
  String get restorationId => 'search';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_stayInMinutes, 'stay');
    registerForRestoration(_radius, 'radius');
  }

  @override
  void dispose() {
    _stayInMinutes.dispose();
    _radius.dispose();
    super.dispose();
  }

  void _showResults() {
    final destination = _destination;
    // The location was still recent when the button was built.
    if (destination == null) return setState(() {});

    final search = ParkingSearch(
      destination: destination,
      visit: Visit(stay: _stay),
      radius: _radius.value,
    );
    unawaited(context.push(AppRoutes.resultsFor(search)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destination = _destination;

    return ReturnListener(
      // The destination may be outdated by now.
      onReturn: () => setState(() {}),
      child: Scaffold(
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
            onPressed: destination == null ? null : _showResults,
            child: Text(l10n.searchButton),
          ),
        ),
        body: SafeArea(
          child: ListView(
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
                onTap: () => context.push(AppRoutes.destination),
              ),
              const SizedBox(height: 24),
              _Label(l10n.searchStayLabel),
              _StaySlider(
                stay: _stay,
                onChanged: (stay) {
                  setState(() => _stayInMinutes.value = stay.inMinutes);
                },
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
                selected: {_radius.value},
                onSelectionChanged: (selection) {
                  setState(() => _radius.value = selection.single);
                },
              ),
            ],
          ),
        ),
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
    const stays = Visit.stays;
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
