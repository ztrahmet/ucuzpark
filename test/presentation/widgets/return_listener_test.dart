import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/widgets/return_listener.dart';

void main() {
  testWidgets('ReturnListener only reports coming back to the app', (
    tester,
  ) async {
    var returns = 0;
    await tester.pumpWidget(
      ReturnListener(onReturn: () => returns++, child: const SizedBox()),
    );
    void goThrough(List<AppLifecycleState> states) {
      states.forEach(tester.binding.handleAppLifecycleStateChanged);
    }

    // A dialog of the phone or the notification shade.
    goThrough([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(returns, 0);

    goThrough([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    expect(returns, 0);

    goThrough([
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    expect(returns, 1);
  });
}
