import 'package:flutter/widgets.dart';
import 'package:ucuzpark/presentation/design/app_motion.dart';
import 'package:ucuzpark/presentation/sheet/sheet.dart';

/// A page in the sheet.
class const SheetPage({
  required final Widget child,

  /// Whether this is one of the pages that lead into each other like a menu.
  /// They also move a bit to the side while they fade.
  final bool isMenu = false,

  super.key,
}) extends Page<void> {
  @override
  Route<void> createRoute(BuildContext context) => _SheetRoute(this);
}

/// A [PageRoute], so that the parts marked with `Morph` can fly between pages.
class _SheetRoute(SheetPage page) extends PageRoute<void> {
  this : super(settings: page);

  static final _ease = CurveTween(curve: Curves.easeInOutCubic);

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildModalBarrier() => const SizedBox.shrink();

  @override
  Duration get transitionDuration {
    final context = navigator?.context;
    return context == null ? AppMotion.page : AppMotion.pageIn(context);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return (settings as SheetPage).child;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final way = SheetScope.of(context).slides ? 0.16 : 0.0;

    return SlideTransition(
      position: animation.drive(
        Tween(begin: Offset(way, 0), end: Offset.zero).chain(_ease),
      ),
      child: SlideTransition(
        position: secondaryAnimation.drive(
          Tween(begin: Offset.zero, end: Offset(-way, 0)).chain(_ease),
        ),
        child: FadeTransition(
          opacity: animation.drive(CurveTween(curve: const Interval(0.4, 1))),
          child: FadeTransition(
            opacity: secondaryAnimation.drive(
              Tween<double>(
                begin: 1,
                end: 0,
              ).chain(CurveTween(curve: const Interval(0, 0.5))),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Animates all pages that close at once, and not only the visible one. The
/// page below them follows the one right above it.
class const SheetTransitions() extends TransitionDelegate<void> {
  @override
  Iterable<RouteTransitionRecord> resolve({
    required List<RouteTransitionRecord> newPageRouteHistory,
    required Map<RouteTransitionRecord?, RouteTransitionRecord>
    locationToExitingPageRoute,
    required Map<RouteTransitionRecord?, List<RouteTransitionRecord>>
    pageRouteToPagelessRoutes,
  }) {
    final result = <RouteTransitionRecord>[];
    void addClosing(RouteTransitionRecord? below, {required bool areOnTop}) {
      var page = locationToExitingPageRoute[below];
      while (page != null) {
        if (page.isWaitingForExitingDecision) {
          areOnTop ? page.markForPop() : page.markForComplete();
        }
        result.add(page);
        page = locationToExitingPageRoute[page];
      }
    }

    addClosing(null, areOnTop: false);
    for (final page in newPageRouteHistory) {
      final isLast = page == newPageRouteHistory.last;
      if (page.isWaitingForEnteringDecision) {
        isLast ? page.markForPush() : page.markForAdd();
      }
      result.add(page);
      addClosing(page, areOnTop: isLast);
    }
    return result;
  }
}
