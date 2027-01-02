import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/presentation/main/short_message.dart';

void main() {
  testWidgets('a short message stays for 5 seconds, also after another one', (
    tester,
  ) async {
    final messages = ShortMessages();
    addTearDown(messages.dispose);
    messages.show('First');
    await tester.pump(const Duration(seconds: 4));
    messages.show('Second');
    await tester.pump(const Duration(seconds: 4));
    expect(messages.value?.text, 'Second');

    await tester.pump(const Duration(seconds: 1));
    expect(messages.value, isNull);
  });
}
