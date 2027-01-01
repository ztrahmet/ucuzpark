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
        _ChoiceSlider(
          values: Visit.stays,
          value: _visit.stay,
          text: l10n.duration,
          details: l10n.searchUntil(
            l10n.dayAndTime(arrival.add(_visit.stay), now: now),
          ),
          onChanged: (stay) => _change(
            visit: Visit(stay: stay, arrival: _visit.arrival),
          ),
        ),
        const SizedBox(height: 24),
        SearchLabel(l10n.searchRadiusLabel),
        _ChoiceSlider(
          values: ParkingSearch.radii,
          value: _choices.radiusInMeters,
          text: l10n.distance,
          onChanged: (radius) => _change(radiusInMeters: radius),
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

/// A slider with one step for each of the [values].
class _ChoiceSlider<T> extends StatelessWidget {
  const _ChoiceSlider({
    required this.values,
    required this.value,
    required this.text,
    required this.onChanged,
    this.details,
  });

  final List<T> values;
  final T value;
  final String Function(T value) text;
  final ValueChanged<T> onChanged;

  /// Shown below the text of the value.
  final String? details;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text(value), style: Theme.of(context).textTheme.headlineSmall),
        if (details case final details?) Text(details),
        Slider(
          value: values.indexOf(value).toDouble(),
          max: values.length - 1,
          divisions: values.length - 1,
          semanticFormatterCallback: (index) => text(values[index.round()]),
          onChanged: (index) => onChanged(values[index.round()]),
        ),
      ],
    );
  }
}
