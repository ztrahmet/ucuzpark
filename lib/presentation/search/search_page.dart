import 'package:flutter/material.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/app_routes.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/search/search_controls.dart';
import 'package:ucuzpark/presentation/widgets/return_listener.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({this.choices = const SearchChoices(), super.key});

  final SearchChoices choices;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  /// Forgets the location of the phone after a while, because the phone has
  /// probably moved.
  Destination? get _destination => switch (widget.choices.destination) {
    CurrentLocation(:final isOutdated) when isOutdated(now: DateTime.now()) =>
      null,
    final destination => destination,
  };

  void _goTo(String path) => context.goTo(path, widget.choices);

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
              SearchLabel(l10n.searchDestinationLabel),
              _DestinationField(
                destination: destination,
                onTap: () => _goTo(AppRoutes.destination),
              ),
              const SizedBox(height: 24),
              SearchControls(
                choices: widget.choices,
                onChanged: (choices) => context.goTo(AppRoutes.search, choices),
              ),
            ],
          ),
        ),
      ),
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
