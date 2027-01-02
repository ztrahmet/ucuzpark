import 'package:flutter/widgets.dart';

/// Keeps a swipe from the lower edge, which leaves the app, away from the
/// pages. They would see the start of it. Taps still reach them.
class const HomeGestureArea({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: .bottomCenter,
      child: GestureDetector(
        behavior: .translucent,
        excludeFromSemantics: true,
        onVerticalDragStart: (_) {},
        child: SizedBox(
          width: double.infinity,
          height: MediaQuery.systemGestureInsetsOf(context).bottom,
        ),
      ),
    );
  }
}
