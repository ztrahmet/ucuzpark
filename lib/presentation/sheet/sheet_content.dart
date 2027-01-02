import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/sheet/sheet.dart';
import 'package:ucuzpark/presentation/sheet/sheet_controller.dart';
import 'package:ucuzpark/presentation/sheet/sheet_room.dart';
import 'package:ucuzpark/presentation/sheet/sheet_scroll.dart';
import 'package:ucuzpark/presentation/sheet/sheet_title.dart';

/// The layout of every page in the sheet.
class const SheetContent({
  /// The name of this page, also for screen readers. It stays visible while
  /// the rest scrolls.
  required final String title,

  required final SheetSize size,

  /// Right below the [title]. It scrolls with the rest.
  final Widget? details,

  /// Shows a button next to the [title] that leads to the page below.
  final VoidCallback? onBack,

  /// Shows a button next to the [title] that closes the page.
  final VoidCallback? onClose,

  /// Takes the place of the [title].
  final Widget? header,

  final List<Widget> slivers = const [],

  /// Always visible at the bottom.
  final Widget? footer,

  /// The user pulled the sheet up, farther than it can rest.
  final VoidCallback? onPulledUp,

  super.key,
}) extends StatefulWidget {
  @override
  State<SheetContent> createState() => _SheetContentState();
}

class _SheetContentState extends State<SheetContent> {
  /// The room for the grip of the sheet.
  static const double _grip = 22;

  final _stops = SheetStops();
  SheetRoom? _room;
  final GlobalKey<State<StatefulWidget>> _headerKey = GlobalKey();
  late final SheetController _sheet = SheetScope.of(context).controller;
  late final _scroll = SheetScrollController(_sheet);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Tells the sheet where it can rest, which depends on the finished layout.
  void _show(SheetRoom room) {
    final header = _headerKey.currentContext?.size?.height;
    if (!mounted || header == null) return;

    final (heights, start) = room.stopsFor(widget.size, header: header);
    // The phone was turned: the sheet starts over.
    if (!room.hasSameScreen(_room)) {
      _stops.rest = _scroll.offset > 0 ? heights.length - 1 : start;
    }
    _room = room;
    _sheet.show(
      _stops
        ..heights = heights
        ..onPulledUp = widget.onPulledUp
        ..onPulledDown = widget.size == .full
            ? SheetScope.of(context).onPulledDown
            : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = SheetRoom.of(context);
    if (ModalRoute.isCurrentOf(context) ?? true) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show(room));
    }

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: widget.title,
      child: Align(
        alignment: .topCenter,
        child: AnimatedBuilder(
          // Pages below the visible one do not follow.
          animation: TickerMode.valuesOf(context).enabled
              ? _sheet.height
              : kAlwaysDismissedAnimation,
          // Only the visible part, where the page ends and has its footer.
          builder: (context, child) => SizedBox(
            height: _sheet.height.value.clamp(0, room.height),
            child: child,
          ),
          child: Stack(
            children: [
              _buildScrollView(context),
              if (widget.footer case final footer?)
                Align(
                  alignment: .bottomCenter,
                  child: _Footer(child: footer),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScrollView(BuildContext context) {
    final header = SafeArea(
      top: false,
      right: false,
      bottom: widget.slivers.isEmpty,
      child: Padding(
        key: _headerKey,
        padding: .only(top: widget.header == null ? 0 : _grip),
        child:
            widget.header ??
            SheetTitle(
              widget.title,
              hasDetails: widget.details != null,
              onBack: widget.onBack,
              onClose: widget.onClose,
            ),
      ),
    );

    return CustomScrollView(
      controller: _scroll,
      keyboardDismissBehavior: .onDrag,
      // Also moves the sheet when everything fits.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: widget.slivers.isEmpty
          ? [SliverToBoxAdapter(child: header)]
          : [
              PinnedHeaderSliver(child: _Header(_scroll, child: header)),
              SliverPadding(
                padding: .fromLTRB(
                  MediaQuery.viewPaddingOf(context).left + SheetTitle.margin,
                  0,
                  SheetTitle.margin,
                  MediaQuery.viewInsetsOf(context).bottom +
                      max(16, MediaQuery.paddingOf(context).bottom) +
                      (widget.footer == null ? 0 : 84),
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    if (widget.details case final details?)
                      SliverPadding(
                        padding: const .only(bottom: 14),
                        sliver: SliverToBoxAdapter(child: details),
                      ),
                    ...widget.slivers,
                  ],
                ),
              ),
            ],
    );
  }
}

/// Throws a shadow on the content as soon as that is scrolled below it.
class const _Header(
  final ScrollController scroll, {
  required final Widget child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final darkest = colors.brightness == .dark ? 0.6 : 0.14;

    return AnimatedBuilder(
      animation: scroll,
      builder: (context, child) {
        final scrolled = scroll.hasClients ? scroll.offset : 0;
        final shadow = darkest * (scrolled / 24).clamp(0, 1);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            boxShadow: [
              BoxShadow(
                color: Color.from(alpha: shadow, red: 0, green: 0, blue: 0),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        );
      },
      child: child,
    );
  }
}

class const _Footer({required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final surface = context.colors.surface;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: .topCenter,
          end: const Alignment(0, -0.4),
          colors: [surface.withValues(alpha: 0), surface],
        ),
      ),
      child: SafeArea(
        top: false,
        right: false,
        minimum: const .fromLTRB(SheetTitle.margin, 12, SheetTitle.margin, 16),
        child: child,
      ),
    );
  }
}
