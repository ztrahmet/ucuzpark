import 'package:flutter/widgets.dart';

/// A box that two pages have in common, with the same [tag] on both. When one
/// page opens the other, the box moves there and takes the other size. What
/// both boxes have inside is marked with [MorphPart] and stays visible, and the
/// rest of their content fades.
class const Morph({
  required final Object tag,
  required final BoxDecoration decoration,

  /// Built again while it moves, so it must not keep any state.
  required final Widget child,

  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: (context, animation, direction, from, to) {
        final isPush = direction == .push;
        return _Flight(
          animation: animation,
          lower: _End.of(isPush ? from : to),
          upper: _End.of(isPush ? to : from),
        );
      },
      child: DecoratedBox(decoration: decoration, child: child),
    );
  }
}

/// A part of the content of a [Morph] that the other box has too, with the same
/// [tag].
class const MorphPart({
  required final Object tag,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final end = context.dependOnInheritedWidgetOfExactType<_FlyingEnd>();
    if (end == null) return child;

    final (key, _) = end.end.parts.putIfAbsent(
      tag,
      () => (GlobalKey(), _withThemeOf(context, child)),
    );
    return Opacity(
      opacity: end.hidden.contains(tag) ? 0 : 1,
      child: KeyedSubtree(key: key, child: child),
    );
  }
}

/// Keeps the text style of [child] when it is drawn outside of its page.
Widget _withThemeOf(BuildContext context, Widget child) {
  return InheritedTheme.capture(
    from: context,
    to: Navigator.of(context).context,
  ).wrap(child);
}

/// The box on one of the two pages, as it was when the flight began.
class _End(final Decoration decoration, final Widget content, final Size size) {
  factory of(BuildContext hero) {
    final box = (hero.widget as Hero).child as DecoratedBox;
    return _End(
      box.decoration,
      _withThemeOf(hero, box.child!),
      (hero.findRenderObject()! as RenderBox).size,
    );
  }

  /// The parts in [content], by their tags.
  final Map<Object, (GlobalKey, Widget)> parts = {};

  Rect placeOf(Object tag, RenderObject box) {
    final part =
        parts[tag]!.$1.currentContext!.findRenderObject()! as RenderBox;
    return part.localToGlobal(Offset.zero, ancestor: box) & part.size;
  }
}

/// Tells each [MorphPart] in the content of [end] that it flies.
class const _FlyingEnd({
  required final _End end,

  /// The parts that are drawn on top instead.
  required final Set<Object> hidden,

  required super.child,
}) extends InheritedWidget {
  @override
  bool updateShouldNotify(_FlyingEnd oldWidget) => hidden != oldWidget.hidden;
}

/// The box between the [lower] and the [upper] page.
class const _Flight({
  /// 0 is the lower page, and 1 the upper one.
  required final Animation<double> animation,

  required final _End lower,
  required final _End upper,
}) extends StatefulWidget {
  @override
  State<_Flight> createState() => _FlightState();
}

class _FlightState extends State<_Flight> {
  /// Where the common parts are on both ends, known after the first frame.
  Map<Object, RectTween> _common = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final _Flight(:lower, :upper) = widget;
      final box = context.findRenderObject()!;
      setState(() {
        _common = {
          for (final tag in lower.parts.keys)
            if (upper.parts.containsKey(tag))
              tag: RectTween(
                begin: lower.placeOf(tag, box),
                end: upper.placeOf(tag, box),
              ),
        };
      });
    });
  }

  Animation<double> _fadeIn(double from, double to) =>
      widget.animation.drive(CurveTween(curve: Interval(from, to)));

  Animation<double> _fadeOut(double from, double to) => widget.animation.drive(
    Tween<double>(
      begin: 1,
      end: 0,
    ).chain(CurveTween(curve: Interval(from, to))),
  );

  @override
  Widget build(BuildContext context) {
    final _Flight(:animation, :lower, :upper) = widget;

    return DecoratedBoxTransition(
      decoration: animation.drive(
        DecorationTween(
          begin: lower.decoration,
          end: upper.decoration,
        ).chain(CurveTween(curve: const Interval(0, 0.5))),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            _buildContent(lower, _fadeOut(0, 0.5)),
            _buildContent(upper, _fadeIn(0.4, 1)),
            for (final MapEntry(key: tag, value: place) in _common.entries)
              AnimatedBuilder(
                animation: animation,
                builder: (context, child) => Positioned.fromRect(
                  rect: place.evaluate(animation)!,
                  child: child!,
                ),
                child: Stack(
                  fit: .expand,
                  children: [
                    _buildPart(lower, tag, place.begin!, _fadeOut(0.5, 1)),
                    _buildPart(upper, tag, place.end!, _fadeIn(0, 0.5)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(_End end, Animation<double> opacity) {
    return FadeTransition(
      opacity: opacity,
      child: OverflowBox(
        alignment: .topLeft,
        minWidth: end.size.width,
        maxWidth: end.size.width,
        minHeight: end.size.height,
        maxHeight: end.size.height,
        child: _FlyingEnd(
          end: end,
          hidden: _common.keys.toSet(),
          child: end.content,
        ),
      ),
    );
  }

  Widget _buildPart(
    _End end,
    Object tag,
    Rect place,
    Animation<double> opacity,
  ) {
    return FadeTransition(
      opacity: opacity,
      child: FittedBox(
        alignment: .topLeft,
        child: SizedBox.fromSize(size: place.size, child: end.parts[tag]!.$2),
      ),
    );
  }
}
