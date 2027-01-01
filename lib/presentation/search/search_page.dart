import 'package:flutter/material.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/app_routes.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/widgets/return_listener.dart';
import 'package:ucuzpark/presentation/widgets/section.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({this.choices = const SearchChoices(), super.key});

  final SearchChoices choices;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  /// Newer than those of the widget until the next frame, so that two quick
  /// changes do not undo each other.
  late SearchChoices _choices = widget.choices;

  @override
  void didUpdateWidget(SearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _choices = widget.choices;
  }

  /// Forgets the location of the phone after a while, because the phone has
  /// probably moved.
  Destination? get _destination => switch (_choices.destination) {
    CurrentLocation(:final isOutdated) when isOutdated(now: DateTime.now()) =>
      null,
    final destination => destination,
  };

  void _goTo(String path) => context.goTo(path, _choices);

  void _change({Duration? stay, int? radiusInMeters}) {
    _choices = _choices.copyWith(
      visit: _choices.visit.copyWith(stay: stay),
      radiusInMeters: radiusInMeters,
    );
    _goTo(AppRoutes.search);
  }

  void _showResults() {
    // The location was still recent when the button was built.
    if (_destination == null) return setState(() {});

    _goTo(AppRoutes.results);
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
              onPressed: () => _goTo(AppRoutes.about),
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
                onTap: () => _goTo(AppRoutes.destination),
              ),
              const SizedBox(height: 24),
              _Label(l10n.searchStayLabel),
              _StaySlider(
                stay: _choices.visit.stay,
                onChanged: (stay) => _change(stay: stay),
              ),
              const SizedBox(height: 24),
              _Label(l10n.searchRadiusLabel),
              SegmentedButton(
                segments: [
                  for (final radius in ParkingSearch.radii)
                    ButtonSegment(
                      value: radius,
                      label: Text(l10n.distance(radius)),
                    ),
                ],
                selected: {_choices.radiusInMeters},
                onSelectionChanged: (selection) {
                  _change(radiusInMeters: selection.single);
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
