import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';

/// Lets the user slide to one of the [values], which are a quarter of an hour
/// apart. The one in the middle is chosen. Only some have their text on the
/// ruler, and the chosen one always has.
class const Ruler<T>({
  required final List<T> values,
  required final T value,
  required final String Function(T value) text,

  /// Whether the value at this index has its text on the ruler. A tap goes to
  /// the next one of them.
  required final bool Function(int index) hasText,

  /// What is chosen here, for screen readers.
  required final String label,

  required final ValueChanged<T> onChanged,
  super.key,
}) extends StatefulWidget {
  @override
  State<Ruler<T>> createState() => _RulerState<T>();
}

class _RulerState<T> extends State<Ruler<T>> {
  static const double _baseStep = 16;

  ScrollController? _controller;
  double _step = _baseStep;
  bool _isUserScrolling = false;
  late int _index = _indexOfValue;

  int get _indexOfValue {
    final index = widget.values.indexOf(widget.value);
    return index < 0 ? 0 : index;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final step = MediaQuery.textScalerOf(context).scale(_baseStep);
    if (_controller == null || step != _step) {
      _step = step;
      _controller?.dispose();
      _controller = ScrollController(initialScrollOffset: _index * step);
    }
  }

  @override
  void didUpdateWidget(Ruler<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // While the user slides, the value only follows.
    if (!_isUserScrolling && _indexOfValue != _index) _moveTo(_indexOfValue);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _moveTo(int index) {
    if (index < 0 || index >= widget.values.length) return;
    if (!_controller!.hasClients) {
      // On a page that was never visible so far.
      _controller!.dispose();
      _controller = ScrollController(initialScrollOffset: index * _step);
      _index = index;
      return;
    }
    _controller!.animateTo(
      index * _step,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  bool _onScroll(ScrollNotification notification) {
    final index = (notification.metrics.pixels / _step).round().clamp(
      0,
      widget.values.length - 1,
    );
    if (index != _index) {
      final distance = (index - _index).abs();
      setState(() => _index = index);
      // Moving there from outside passes other values, which nobody chose.
      if (notification is ScrollUpdateNotification && _isUserScrolling) {
        // Not when it is thrown, where they would come all at once.
        if (distance == 1) HapticFeedback.selectionClick().ignore();
        widget.onChanged(widget.values[index]);
      }
    }
    switch (notification) {
      case ScrollStartNotification(:final dragDetails):
        _isUserScrolling = dragDetails != null;
      case ScrollEndNotification():
        _isUserScrolling = false;
        // A finger may have stopped it on the way to another value.
        if (_index != _indexOfValue) widget.onChanged(widget.values[_index]);
      default:
        break;
    }
    return true;
  }

  void _choose(int? index) {
    if (index == null || index < 0 || index >= widget.values.length) return;
    widget.onChanged(widget.values[index]);
  }

  /// The next value with a text, or null at the end.
  int? _next({required bool isLater}) {
    final indexes = isLater
        ? [for (var i = _index + 1; i < widget.values.length; i++) i]
        : [for (var i = _index - 1; i >= 0; i--) i];
    return indexes.where(widget.hasText).firstOrNull;
  }

  void _onTap(double distanceFromMiddle) {
    final tapped = (_controller!.offset + distanceFromMiddle) / _step;
    _choose(
      [
        for (var i = 0; i < widget.values.length; i++)
          if (widget.hasText(i)) i,
      ].reduce((a, b) => (a - tapped).abs() <= (b - tapped).abs() ? a : b),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final values = widget.values;
    final (later, earlier) = (_next(isLater: true), _next(isLater: false));
    String? textAt(int? index) =>
        index == null ? null : widget.text(values[index]);

    return Semantics(
      slider: true,
      label: widget.label,
      value: textAt(_index),
      increasedValue: textAt(later),
      decreasedValue: textAt(earlier),
      onIncrease: later == null ? null : () => _choose(later),
      onDecrease: earlier == null ? null : () => _choose(earlier),
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.timeLater): () => _choose(_index + 1),
        CustomSemanticsAction(label: l10n.timeEarlier): () =>
            _choose(_index - 1),
      },
      excludeSemantics: true,
      child: FocusableActionDetector(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(1),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-1),
        },
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) => _choose(_index + intent.by),
          ),
        },
        child: LayoutBuilder(
          builder: (context, constraints) => GestureDetector(
            onTapUp: (details) =>
                _onTap(details.localPosition.dx - constraints.maxWidth / 2),
            child: SizedBox(
              height: MediaQuery.textScalerOf(context).scale(30) + 34,
              child: Stack(
                alignment: .bottomCenter,
                children: [
                  _buildScale(constraints.maxWidth),
                  Positioned(
                    bottom: 34,
                    child: _ChosenText(widget.text(values[_index])),
                  ),
                  Positioned(
                    bottom: 5,
                    child: Container(
                      width: 6,
                      height: 26,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        borderRadius: .circular(3),
                        border: Border.all(color: colors.ink),
                      ),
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

  /// What moves. It fades out to both sides.
  Widget _buildScale(double width) {
    return ShaderMask(
      blendMode: .dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          Color(0x00000000),
          Color(0xFF000000),
          Color(0xFF000000),
          Color(0x00000000),
        ],
        stops: [0, 0.22, 0.78, 1],
      ).createShader(bounds),
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ListView.builder(
          // A new one for another text size, which starts at the same value.
          key: ValueKey(_step),
          controller: _controller,
          scrollDirection: .horizontal,
          physics: _SnapPhysics(step: _step),
          padding: .symmetric(horizontal: (width - _step) / 2),
          itemExtent: _step,
          itemCount: widget.values.length,
          itemBuilder: (context, index) => _Mark(
            widget.hasText(index) ? widget.text(widget.values[index]) : null,
          ),
        ),
      ),
    );
  }
}

class const _StepIntent(final int by) extends Intent;

/// The line of one value on the scale, and its [text] above if it has one.
class const _Mark(final String? text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Expanded(
          child: switch (text) {
            final text? => OverflowBox(
              minWidth: 0,
              maxWidth: double.infinity,
              minHeight: 0,
              child: Text(
                text,
                style: _textStyle.copyWith(color: colors.muted),
              ),
            ),
            null => const SizedBox.shrink(),
          },
        ),
        SizedBox(
          height: 34,
          child: Center(
            child: Container(
              width: 2,
              height: text == null ? 10 : 18,
              color: text == null ? colors.line : colors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// The chosen value, on top of the texts that pass below it.
class const _ChosenText(final String text) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final surface = context.colors.surface;

    return IgnorePointer(
      child: Container(
        height: MediaQuery.textScalerOf(context).scale(30),
        alignment: .center,
        padding: const .symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: surface,
          boxShadow: [
            BoxShadow(color: surface, blurRadius: 6, spreadRadius: 4),
          ],
        ),
        child: Text(
          text,
          maxLines: 1,
          style: _textStyle.copyWith(fontSize: 19, fontWeight: .w700),
        ),
      ),
    );
  }
}

final TextStyle _textStyle = AppText.label.copyWith(
  fontSize: 15,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Stops exactly at a value.
class const _SnapPhysics({required final double step, super.parent})
    extends ScrollPhysics {
  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) {
    return _SnapPhysics(step: step, parent: buildParent(ancestor));
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final natural = super.createBallisticSimulation(position, velocity);
    // Long after it has stopped. A spring has no value at infinity.
    final end = natural?.x(60) ?? position.pixels;
    final target = ((end / step).round() * step).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(
      const SpringDescription(mass: 1, stiffness: 120, damping: 22),
      position.pixels,
      target,
      velocity,
    );
  }
}
