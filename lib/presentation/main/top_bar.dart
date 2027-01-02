import 'package:flutter/widgets.dart';
import 'package:ucuzpark/domain/models/destination.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_motion.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/format.dart';
import 'package:ucuzpark/presentation/now.dart';

/// The buttons above the map. The map fades out behind them.
class const TopBar({
  /// Whether this is the start page, which shows the name of the app.
  required final bool isStart,

  required final Destination? destination,
  required final VoidCallback onBack,
  required final VoidCallback onSearch,
  required final VoidCallback onSettings,
  super.key,
}) extends StatelessWidget {
  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final destination = this.destination;

    return Stack(
      clipBehavior: .none,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Container(
              // From the edge of the phone, also below the connection bar.
              height:
                  MediaQueryData.fromView(View.of(context)).viewPadding.top +
                  height +
                  44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: .topCenter,
                  end: .bottomCenter,
                  colors: [
                    for (final alpha in const [1.0, 0.82, 0.34, 0.0])
                      colors.map.withValues(alpha: alpha),
                  ],
                  stops: const [0.12, 0.45, 0.74, 1],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          minimum: const .only(top: 8),
          child: Padding(
            padding: const .symmetric(horizontal: 12, vertical: 4),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppMotion.pageIn(context),
                    child: isStart
                        ? Padding(
                            padding: const .only(left: 8),
                            child: Align(
                              alignment: .centerLeft,
                              heightFactor: 1,
                              child: Semantics(
                                header: true,
                                child: Text(
                                  l10n.appTitle,
                                  style: AppText.title.copyWith(
                                    fontWeight: .w800,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Row(
                            spacing: 8,
                            children: [
                              _Floating(
                                onTap: onBack,
                                label: l10n.back,
                                child: const AppIcon(AppIcons.back, size: 22),
                              ),
                              Expanded(
                                child: Center(
                                  heightFactor: 1,
                                  child: destination == null
                                      ? null
                                      : _Floating(
                                          onTap: onSearch,
                                          child: _DestinationName(destination),
                                        ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                _Floating(
                  onTap: onSettings,
                  label: l10n.settingsTitle,
                  child: const AppIcon(AppIcons.settings, size: 22),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class const _DestinationName(final Destination destination)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isPhone = destination is CurrentLocation;

    return Padding(
      padding: const .symmetric(horizontal: 6),
      child: Row(
        mainAxisSize: .min,
        children: [
          AppIcon(isPhone ? AppIcons.location : AppIcons.search, size: 18),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              context.l10n.destinationName(destination, now: context.now),
              maxLines: 1,
              overflow: .ellipsis,
              style: AppText.label,
            ),
          ),
        ],
      ),
    );
  }
}

/// A button on top of the map.
class const _Floating({
  required final VoidCallback onTap,
  required final Widget child,
  final String? label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = colors.brightness == .dark;

    return Tappable(
      onTap: onTap,
      label: label,
      radius: 24,
      child: Container(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        padding: const .symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: .circular(24),
          border: isDark ? Border.all(color: colors.line) : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 14,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    );
  }
}
