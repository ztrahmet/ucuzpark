import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_icon.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/buttons.dart';
import 'package:ucuzpark/presentation/design/texts.dart';

/// A box for one fact.
class const Tile({required final Widget child, super.key})
    extends StatelessWidget {
  static const double radius = 26;
  static const padding = EdgeInsets.symmetric(horizontal: 18, vertical: 16);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.colors.raised,
        borderRadius: .circular(radius),
      ),
      child: child,
    );
  }
}

/// A fact and its explanation, with a picture beside them.
class const FactTile({
  required final Widget fact,
  required final String details,
  required final Widget picture,
  super.key,
}) extends StatelessWidget {
  /// The room for a picture, so that all of them are below each other.
  static const double pictureSize = 56;

  @override
  Widget build(BuildContext context) {
    return Tile(
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                spacing: 2,
                children: [
                  DefaultTextStyle.merge(style: AppText.title, child: fact),
                  SmallText(details),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox.square(
              dimension: pictureSize,
              child: Center(child: picture),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [child] only after a tap on the [title].
class const Expandable({
  required final String title,
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  @override
  State<Expandable> createState() => _ExpandableState();
}

class _ExpandableState extends State<Expandable> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.raised,
        borderRadius: .circular(Tile.radius),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Semantics(
            expanded: _isOpen,
            child: Tappable(
              onTap: () => setState(() => _isOpen = !_isOpen),
              radius: Tile.radius,
              child: Container(
                padding: Tile.padding,
                child: Row(
                  children: [
                    Expanded(child: Text(widget.title, style: AppText.label)),
                    Transform.rotate(
                      angle: _isOpen ? -pi / 2 : pi / 2,
                      child: const AppIcon(AppIcons.next, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isOpen)
            Padding(
              padding: Tile.padding.copyWith(top: 0),
              child: widget.child,
            ),
        ],
      ),
    );
  }
}
