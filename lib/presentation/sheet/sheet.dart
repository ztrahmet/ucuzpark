import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/sheet/sheet_controller.dart';
import 'package:ucuzpark/presentation/sheet/sheet_page.dart';
import 'package:ucuzpark/presentation/sheet/sheet_room.dart';
import 'package:ucuzpark/presentation/sheet/sheet_title.dart';

/// The only sheet of the app. All [pages] are in it, and it changes its height
/// when another one becomes visible.
class const Sheet({
  required final SheetController controller,

  /// The visible one last.
  required final List<SheetPage> pages,

  /// The user pulled down a page with [SheetSize.full].
  required final VoidCallback onPulledDown,

  super.key,
}) extends StatefulWidget {
  @override
  State<Sheet> createState() => _SheetState();
}

class _SheetState extends State<Sheet> {
  final _morphs = HeroController();

  /// How the pages change now, or did the last time.
  bool _slides = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.controller.configure(
      SheetRoom.of(context),
      isAnimated: !MediaQuery.disableAnimationsOf(context),
    );
  }

  @override
  void didUpdateWidget(Sheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (old, now) = (oldWidget.pages.last, widget.pages.last);
    if (old.key != now.key) _slides = old.isMenu && now.isMenu;
  }

  @override
  void dispose() {
    _morphs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final room = SheetRoom.of(context);
    const corner = Radius.circular(SheetTitle.corner);
    final radius = BorderRadius.only(
      topLeft: room.isBeside ? Radius.zero : corner,
      topRight: corner,
    );

    return SheetScope(
      controller: widget.controller,
      slides: _slides,
      onPulledDown: widget.onPulledDown,
      child: Align(
        alignment: .bottomLeft,
        child: AnimatedBuilder(
          animation: widget.controller.height,
          builder: (context, child) => SizedBox(
            width: room.width,
            height: max(0, widget.controller.height.value),
            child: child,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: radius,
              boxShadow: const [
                BoxShadow(color: Color(0x1F000000), blurRadius: 16),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                children: [
                  // Always as large as possible, so that parts can fly between
                  // the pages while the height changes.
                  OverflowBox(
                    alignment: .topCenter,
                    minHeight: room.height,
                    maxHeight: room.height,
                    child: Navigator(
                      pages: widget.pages,
                      observers: [_morphs],
                      transitionDelegate: const SheetTransitions(),
                      // Only a new address closes pages.
                      onDidRemovePage: (_) {},
                    ),
                  ),
                  const Align(alignment: .topCenter, child: _Grip()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives the pages access to the sheet around them.
class const SheetScope({
  required final SheetController controller,

  /// Whether the pages also move to the side while they fade.
  required final bool slides,

  required final VoidCallback onPulledDown,
  required super.child,
  super.key,
}) extends InheritedWidget {
  static SheetScope of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SheetScope>()!;
  }

  @override
  bool updateShouldNotify(SheetScope oldWidget) {
    return slides != oldWidget.slides || controller != oldWidget.controller;
  }
}

/// Shows that the sheet can be pulled.
class const _Grip() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 40,
        height: 5,
        margin: const .only(top: 9),
        decoration: BoxDecoration(
          color: context.colors.line,
          borderRadius: .circular(3),
        ),
      ),
    );
  }
}
