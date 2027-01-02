import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/parking_search.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/format.dart';

/// Pulling it to the side makes the circle larger or smaller.
class const RadiusHandle({
  required final int radiusInMeters,
  required final ValueChanged<int> onChanged,
  super.key,
}) extends StatefulWidget {
  @override
  State<RadiusHandle> createState() => _RadiusHandleState();
}

class _RadiusHandleState extends State<RadiusHandle> {
  static const double _pixelsPerStep = 30;

  double _pulled = 0;
  int _startIndex = 0;

  int get _index => ParkingSearch.radii.indexOf(widget.radiusInMeters);

  void _choose(int index) {
    final radius =
        ParkingSearch.radii[index.clamp(0, ParkingSearch.radii.length - 1)];
    if (radius == widget.radiusInMeters) return;
    HapticFeedback.selectionClick().ignore();
    widget.onChanged(radius);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    const radii = ParkingSearch.radii;
    String? textAt(int index) =>
        index < 0 || index >= radii.length ? null : l10n.distance(radii[index]);

    return Semantics(
      slider: true,
      label: l10n.distanceChoose,
      value: textAt(_index),
      increasedValue: textAt(_index + 1),
      decreasedValue: textAt(_index - 1),
      onIncrease: _index + 1 < radii.length ? () => _choose(_index + 1) : null,
      onDecrease: _index > 0 ? () => _choose(_index - 1) : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: .opaque,
        onPanStart: (_) {
          _pulled = 0;
          _startIndex = _index;
        },
        onPanUpdate: (details) {
          _pulled += details.delta.dx;
          _choose(_startIndex + (_pulled / _pixelsPerStep).round());
        },
        child: Container(
          constraints: const BoxConstraints(minWidth: 84, minHeight: 48),
          alignment: .center,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.ink,
              borderRadius: .circular(20),
            ),
            child: Padding(
              padding: const .fromLTRB(8, 5, 10, 5),
              child: Row(
                mainAxisSize: .min,
                children: [
                  AppIcon(AppIcons.widen, size: 15, color: colors.surface),
                  const SizedBox(width: 5),
                  Text(
                    l10n.distance(widget.radiusInMeters),
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.4),
                    style: AppText.label.copyWith(
                      fontSize: 13,
                      color: colors.surface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
