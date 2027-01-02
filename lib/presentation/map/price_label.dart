import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/map/map_layout.dart';

/// The price of a car park on the map.
class const PriceLabel(
  final MapLabel label,
  final TextScaler textScaler, {
  super.key,
}) extends StatelessWidget {
  static TextStyle style({required bool isLarge}) {
    return AppText.price(isLarge ? 18 : 14);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final (:option, :text, rect: _, :isBest, :isSelected) = label;
    final isUsable = option.isAvailable;
    final (background, ink) = isSelected
        ? (colors.ink, colors.surface)
        : isBest
        ? (colors.accent, colors.onAccent)
        : (colors.surface, isUsable ? colors.ink : colors.muted);

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${option.carPark.name}, '
          '${l10n.noPriceReason(option) ?? l10n.price(option.kurus)}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: .circular(30),
          border: isUsable ? null : Border.all(color: colors.line),
          boxShadow: isUsable
              ? const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            text,
            textScaler: textScaler,
            maxLines: 1,
            style: style(isLarge: isBest || isSelected).copyWith(color: ink),
          ),
        ),
      ),
    );
  }
}
