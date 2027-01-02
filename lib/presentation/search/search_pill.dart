import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/morph.dart';

/// "Where to?" on the start page, which becomes the text field of the search.
class const SearchPill({
  /// Where the user types, which is only there in the search.
  final Widget? field,

  final Widget? button,

  /// Whether nothing was typed yet.
  final bool isEmpty = true,

  super.key,
}) extends StatelessWidget {
  static const double radius = 31;

  /// Where the hint and the typed text begin.
  static const double _textStart = 58;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isButton = field == null;

    return Stack(
      alignment: .center,
      children: [
        Morph(
          tag: SearchPill,
          decoration: BoxDecoration(
            color: colors.raised,
            borderRadius: .circular(radius),
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 2 * radius),
            padding: .fromLTRB(22, 7, isButton ? 22 : 8, 7),
            child: Row(
              children: [
                const MorphPart(
                  tag: AppIcons.search,
                  child: AppIcon(AppIcons.search, size: 24),
                ),
                const SizedBox(width: _textStart - 22 - 24),
                Expanded(
                  child: Align(
                    alignment: .centerLeft,
                    heightFactor: 1,
                    child: MorphPart(
                      tag: 'hint',
                      child: Opacity(
                        opacity: isEmpty ? 1 : 0,
                        child: ExcludeSemantics(
                          excluding: !isButton,
                          child: Text(
                            context.l10n.destinationWhere,
                            maxLines: isButton ? null : 1,
                            style: AppText.title.copyWith(
                              color: isButton ? colors.ink : colors.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ?button,
              ],
            ),
          ),
        ),
        if (field case final field?)
          Positioned(left: _textStart, right: 8 + 48, child: field),
      ],
    );
  }
}
