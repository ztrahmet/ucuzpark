import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/texts.dart';

/// Makes [child] a button: for fingers, keyboards and screen readers.
class const Tappable({
  /// Null while it cannot be used.
  required final VoidCallback? onTap,

  required final Widget child,

  /// What screen readers say. The texts in [child] by default.
  final String? label,

  /// For a choice between several buttons.
  final bool? isSelected,

  /// How round the corners of [child] are.
  final double radius = 20,

  super.key,
}) extends StatefulWidget {
  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _isPressed = false;
  bool _hasFocus = false;

  void _press({required bool isPressed}) {
    setState(() => _isPressed = isPressed);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final isEnabled = onTap != null;

    return Semantics(
      button: true,
      enabled: isEnabled,
      selected: widget.isSelected,
      label: widget.label,
      onTap: onTap,
      child: ExcludeSemantics(
        excluding: widget.label != null,
        child: FocusableActionDetector(
          enabled: isEnabled,
          mouseCursor: isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
          onShowFocusHighlight: (hasFocus) {
            setState(() => _hasFocus = hasFocus);
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => onTap?.call(),
            ),
          },
          child: GestureDetector(
            behavior: .opaque,
            excludeFromSemantics: true,
            onTap: onTap,
            onTapDown: isEnabled ? (_) => _press(isPressed: true) : null,
            onTapUp: isEnabled ? (_) => _press(isPressed: false) : null,
            onTapCancel: isEnabled ? () => _press(isPressed: false) : null,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 100),
              opacity: _isPressed ? 0.6 : 1,
              child: DecoratedBox(
                position: .foreground,
                decoration: BoxDecoration(
                  borderRadius: .circular(widget.radius),
                  border: _hasFocus
                      ? Border.all(color: context.colors.location, width: 3)
                      : null,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small round button with only an icon.
class const IconTapButton({
  required final AppIcons icon,
  required final String label,
  required final VoidCallback? onTap,

  /// Whether it has a background of its own.
  final bool isRaised = false,

  super.key,
}) extends StatelessWidget {
  /// What can be tapped.
  static const double size = 48;

  /// The background, if it has one.
  static const double circle = 40;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tappable(
      onTap: onTap,
      label: label,
      radius: size / 2,
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Container(
            width: circle,
            height: circle,
            alignment: .center,
            decoration: isRaised
                ? BoxDecoration(color: colors.raised, shape: .circle)
                : null,
            child: AppIcon(icon, color: isRaised ? colors.ink : colors.muted),
          ),
        ),
      ),
    );
  }
}

/// The most important button of a page.
class const MainButton({
  required final String text,
  required final VoidCallback? onTap,
  final AppIcons? icon,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tappable(
      onTap: onTap,
      radius: 30,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const .symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: colors.ink,
          borderRadius: .circular(30),
        ),
        child: Row(
          mainAxisAlignment: .center,
          children: [
            if (icon case final icon?) ...[
              AppIcon(icon, size: 24, color: colors.surface),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                text,
                textAlign: .center,
                style: AppText.label.copyWith(
                  color: colors.surface,
                  fontSize: 18,
                  fontWeight: .w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lets the user choose one of a few [values], which are all visible.
class const ChoiceBar<T>({
  required final List<T> values,
  required final T value,
  required final String Function(T value) text,
  required final ValueChanged<T> onChanged,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const .all(4),
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: .circular(28),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: .stretch,
          children: [
            for (final other in values)
              Expanded(
                child: Tappable(
                  onTap: () => onChanged(other),
                  isSelected: other == value,
                  radius: 24,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const .all(4),
                    alignment: .center,
                    decoration: BoxDecoration(
                      color: other == value
                          ? colors.surface
                          : colors.surface.withValues(alpha: 0),
                      borderRadius: .circular(24),
                    ),
                    child: Text(
                      text(other),
                      textAlign: .center,
                      style: AppText.label.copyWith(
                        fontSize: 15,
                        color: other == value ? colors.ink : colors.muted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Turns something on and off. The whole row can be tapped.
class const SwitchRow({
  required final String title,
  required final String details,
  required final bool value,
  required final ValueChanged<bool> onChanged,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: Tappable(
          onTap: () {
            HapticFeedback.selectionClick().ignore();
            onChanged(!value);
          },
          child: Padding(
            padding: const .symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: TitleWithDetails(title: title, details: details),
                ),
                const SizedBox(width: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 58,
                  height: 34,
                  padding: const .all(4),
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: value ? colors.accent : colors.line,
                    borderRadius: .circular(17),
                  ),
                  child: Container(
                    width: 26,
                    decoration: BoxDecoration(
                      color: value ? colors.onAccent : AppColors.light.surface,
                      shape: .circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a page in the browser.
class const LinkButton(
  final String text, {
  required final VoidCallback onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      radius: 12,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: .min,
          children: [
            const AppIcon(AppIcons.link, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                style: AppText.label.copyWith(decoration: .underline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
