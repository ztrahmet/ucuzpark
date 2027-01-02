import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/istanbul_time.dart';
import 'package:ucuzpark/domain/models/visit.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/ruler.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/now.dart';

/// Lets the user choose when to arrive and when to leave, with one ruler for
/// both.
class const TimeChooser({
  required final Visit visit,
  required final ValueChanged<Visit> onChanged,
  super.key,
}) extends StatefulWidget {
  @override
  State<TimeChooser> createState() => _TimeChooserState();
}

class _TimeChooserState extends State<TimeChooser> {
  bool _isForArrival = false;

  /// What the user sees here. The results may know it a moment later.
  late Visit _visit = widget.visit;
  Timer? _telling;

  @override
  void didUpdateWidget(TimeChooser oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_telling == null) _visit = widget.visit;
  }

  @override
  void dispose() {
    _telling?.cancel();
    super.dispose();
  }

  void _choose(Visit visit) {
    setState(() => _visit = visit);
    // The results are sorted and drawn again each time, which would be too much
    // for every step of the ruler.
    _telling ??= Timer(const Duration(milliseconds: 80), () {
      _telling = null;
      widget.onChanged(_visit);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = context.now;
    final Visit(:stay) = _visit;
    final arrival = _visit.arrivalAt(now);
    final isLater = _visit.isLater(now);
    final leaving = arrival.add(stay);

    // It stays visible above the list, and would leave no room for it.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Column(
        children: [
          Padding(
            padding: const .symmetric(horizontal: 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Two of them fit, also with large text.
                final maxWidth = (constraints.maxWidth - _Way.minWidth) / 2;
                return Row(
                  children: [
                    _TimeButton(
                      label: daysUntil(arrival, now: now) == 0
                          ? l10n.timeArrive
                          : l10n.timeArriveTomorrow,
                      time: isLater ? l10n.clock(arrival) : l10n.timeNow,
                      isSelected: _isForArrival,
                      maxWidth: maxWidth,
                      onTap: () => setState(() => _isForArrival = true),
                    ),
                    const Expanded(child: _Way()),
                    _TimeButton(
                      label: switch (daysUntil(leaving, now: now)) {
                        0 => l10n.timeLeave,
                        1 => l10n.timeLeaveTomorrow,
                        _ => l10n.timeLeaveInTwoDays,
                      },
                      time: l10n.clock(leaving),
                      isSelected: !_isForArrival,
                      maxWidth: maxWidth,
                      onTap: () => setState(() => _isForArrival = false),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          if (_isForArrival) _buildArrivals(context) else _buildStays(context),
        ],
      ),
    );
  }

  Widget _buildArrivals(BuildContext context) {
    final l10n = context.l10n;
    final now = context.now;
    final Visit(:stay, :arrival) = _visit;
    final quarters = nextQuarters(now: now);

    return Ruler<DateTime?>(
      key: const ValueKey('arrival'),
      label: l10n.timeChooseArrival,
      values: [null, ...quarters],
      value: _visit.isLater(now) ? arrival : null,
      text: (time) => time == null ? l10n.timeNow : l10n.clock(time),
      // The first full hour may be too close to "now".
      hasText: (index) =>
          index == 0 || (index > 2 && quarters[index - 1].minute == 0),
      onChanged: (arrival) {
        _choose(Visit(stay: stay, arrival: arrival));
      },
    );
  }

  Widget _buildStays(BuildContext context) {
    final l10n = context.l10n;
    final Visit(:stay, :arrival) = _visit;

    return Ruler<Duration>(
      key: const ValueKey('stay'),
      label: l10n.timeChooseStay,
      values: Visit.stays,
      value: stay,
      text: l10n.duration,
      hasText: (index) => index == 0 || Visit.stays[index].inMinutes % 60 == 0,
      onChanged: (stay) {
        _choose(Visit(stay: stay, arrival: arrival));
      },
    );
  }
}

class const _TimeButton({
  required final String label,
  required final String time,
  required final bool isSelected,
  required final double maxWidth,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Tappable(
        onTap: onTap,
        isSelected: isSelected,
        radius: 18,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const .symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.raised
                : colors.raised.withValues(alpha: 0),
            borderRadius: .circular(18),
          ),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Text(
                label,
                style: AppText.small.copyWith(
                  fontSize: 13,
                  height: 1.2,
                  color: colors.muted,
                ),
              ),
              Text(time, style: AppText.time),
            ],
          ),
        ),
      ),
    );
  }
}

/// The line from arriving to leaving.
class const _Way() extends StatelessWidget {
  static const double minWidth = 24;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const .symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(child: Container(height: 2, color: colors.line)),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: colors.ink, shape: .circle),
          ),
        ],
      ),
    );
  }
}
