import 'package:flutter/material.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/app_routes.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/widgets/section.dart';

/// Lets the user choose when to arrive, how long to stay and how far away to
/// park.
class SearchControls extends StatefulWidget {
  const SearchControls({
    required this.choices,
    required this.onChanged,
    super.key,
  });

  final SearchChoices choices;
  final ValueChanged<SearchChoices> onChanged;

  @override
  State<SearchControls> createState() => _SearchControlsState();
}

class _SearchControlsState extends State<SearchControls> {
  /// Newer than those of the widget until the next frame, so that two quick
  /// changes do not undo each other.
  late SearchChoices _choices = widget.choices;

  Visit get _visit => _choices.visit;

  @override
  void didUpdateWidget(SearchControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.choices != widget.choices) _choices = widget.choices;
  }

  void _change({Visit? visit, int? radiusInMeters}) {
    setState(() {
      _choices = _choices.copyWith(
        visit: visit,
        radiusInMeters: radiusInMeters,
      );
    });
    widget.onChanged(_choices);
  }

  Future<void> _chooseArrival() async {
    final clock = toIstanbulClock(_visit.arrivalAt(DateTime.now()));
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: clock.hour, minute: clock.minute),
      // The app shows all times like this.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;

    final arrival = nextTimeInIstanbul(
      Duration(hours: time.hour, minutes: time.minute),
      now: DateTime.now(),
    );
    _change(
      visit: Visit(stay: _visit.stay, arrival: arrival),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final arrival = _visit.arrivalAt(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchLabel(l10n.searchArrivalLabel),
        Card.outlined(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(l10n.arrival(_visit, now: now)),
            trailing: _visit.isLater(now)
                ? IconButton(
                    onPressed: () => _change(visit: Visit(stay: _visit.stay)),
                    tooltip: l10n.searchArriveNow,
                    icon: const Icon(Icons.close),
                  )
                : null,
            onTap: _chooseArrival,
          ),
        ),
        const SizedBox(height: 24),
        SearchLabel(l10n.searchStayLabel),
        _StaySlider(
          stay: _visit.stay,
          until: l10n.searchUntil(
            l10n.dayAndTime(arrival.add(_visit.stay), now: now),
          ),
          onChanged: (stay) => _change(
            visit: Visit(stay: stay, arrival: _visit.arrival),
          ),
        ),
        const SizedBox(height: 24),
        SearchLabel(l10n.searchRadiusLabel),
        SegmentedButton(
          segments: [
            for (final radius in ParkingSearch.radii)
              ButtonSegment(value: radius, label: Text(l10n.distance(radius))),
          ],
          selected: {_choices.radiusInMeters},
          onSelectionChanged: (selection) {
            _change(radiusInMeters: selection.single);
          },
        ),
      ],
    );
  }
}

/// The question above a choice.
class SearchLabel extends StatelessWidget {
  const SearchLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SectionTitle(text),
    );
  }
}

class _StaySlider extends StatelessWidget {
  const _StaySlider({
    required this.stay,
    required this.until,
    required this.onChanged,
  });

  final Duration stay;
  final String until;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    const stays = Visit.stays;
    final texts = Theme.of(context).textTheme;
    String text(double index) => context.l10n.duration(stays[index.round()]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.duration(stay), style: texts.headlineSmall),
        Text(until),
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
