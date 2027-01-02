import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/sheet/sheet_controller.dart';
import 'package:ucuzpark/presentation/sheet/sheet_room.dart';

/// The credit that the map asks for. It must always be visible.
class const MapCredit({
  /// The credit stays right above it.
  required final SheetController sheet,

  required final VoidCallback onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final room = SheetRoom.of(context);

    return AnimatedBuilder(
      animation: sheet.height,
      builder: (context, child) => Positioned(
        right: MediaQuery.viewPaddingOf(context).right + 4,
        bottom: room.covered(sheet.height.value).bottom + 10,
        child: child!,
      ),
      child: GestureDetector(
        // A finger on it also reaches the map, which can be pinched there.
        behavior: .translucent,
        onTap: onTap,
        child: IgnorePointer(
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: .bottomRight,
            padding: const .all(6),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.map.withValues(alpha: 0.85),
                borderRadius: .circular(9),
              ),
              child: Padding(
                padding: const .symmetric(horizontal: 7, vertical: 2),
                child: Text(
                  context.l10n.mapCredit,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.4),
                  style: AppText.small.copyWith(fontSize: 11),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
