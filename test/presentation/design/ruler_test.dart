import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucuzpark/l10n/l10n.dart';
import 'package:ucuzpark/presentation/design/app_scrolling.dart';
import 'package:ucuzpark/presentation/design/app_theme.dart';
import 'package:ucuzpark/presentation/design/ruler.dart';

void main() {
  late List<int> chosen;
  late int value;

  setUp(() => chosen = []);

  Future<void> show(WidgetTester tester, int start) async {
    value = start;
    await tester.pumpWidget(
      WidgetsApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        color: AppColors.light.accent,
        builder: (context, _) => AppTheme(
          colors: AppColors.light,
          // Every page of the app has one.
          child: FocusScope(
            autofocus: true,
            child: ScrollConfiguration(
              behavior: const AppScrolling(),
              child: StatefulBuilder(
                builder: (context, setState) => Ruler(
                  values: [for (var i = 1; i <= 40; i++) i],
                  hasText: (index) => index % 4 == 0,
                  value: value,
                  text: (value) => '$value h',
                  label: 'Stay',
                  onChanged: (next) {
                    chosen.add(next);
                    // In the app, the new value takes a moment too.
                    WidgetsBinding.instance
                      ..addPostFrameCallback(
                        (_) => setState(() => value = next),
                      )
                      ..scheduleFrame();
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The text on the scale, and not the one of the chosen value above it.
  Finder mark(int value) => find.text('$value h').first;

  /// Which value is in the middle.
  double middle(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels /
          tester.widget<ListView>(find.byType(ListView)).itemExtent! +
      1;

  testWidgets('chooses every value it passes, and stops at one', (
    tester,
  ) async {
    await show(tester, 2);
    await tester.timedDrag(
      find.byType(Ruler<int>),
      const Offset(-16 * 2.3 - 20, 0),
      const Duration(seconds: 2),
    );
    await tester.pumpAndSettle();

    expect(chosen, [3, 4]);
    expect(middle(tester), closeTo(4, 0.01));
    // It has no text on the scale.
    expect(tester.getCenter(find.text('4 h')).dx, closeTo(400, 1));
  });

  testWidgets('can be slid far to both sides', (tester) async {
    await show(tester, 2);
    final ruler = find.byType(Ruler<int>);
    await tester.drag(ruler, const Offset(-900, 0));
    await tester.pumpAndSettle();
    expect(value, 40);

    await tester.drag(ruler, const Offset(900, 0));
    await tester.pumpAndSettle();
    expect(value, 1);
  });

  testWidgets('follows a fast finger', (tester) async {
    await show(tester, 1);
    await tester.timedDrag(
      find.byType(Ruler<int>),
      const Offset(-16 * 12.0 - 20, 0),
      const Duration(milliseconds: 120),
    );
    // Without this, the ruler would fight with its own, older values.
    expect(chosen.last, greaterThanOrEqualTo(12));
    await tester.pumpAndSettle();
    expect(value, greaterThanOrEqualTo(12));
    final sorted = [...chosen]..sort();
    expect(chosen, sorted);
  });

  testWidgets('goes to a tapped value without passing others', (tester) async {
    await show(tester, 2);
    // Next to the text is close enough.
    await tester.tapAt(tester.getCenter(mark(5)) + const Offset(20, 0));
    await tester.pumpAndSettle();

    expect(chosen, [5]);
    expect(middle(tester), closeTo(5, 0.01));
  });

  testWidgets('always has the value in the middle when it rests', (
    tester,
  ) async {
    await show(tester, 1);
    for (var frames = 2; frames < 16; frames += 3) {
      // A finger stops it on the way to the tapped value.
      await tester.tap(mark(9));
      await tester.pump();
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(Ruler<int>)) + const Offset(0, 20),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await finger.cancel();
      await tester.pumpAndSettle();
      expect(
        middle(tester),
        closeTo(value, 0.05),
        reason: 'after $frames frames',
      );

      await tester.tap(mark(1));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('resists at its end like a list', (tester) async {
    await show(tester, 1);
    final first = mark(1);
    final finger = await tester.startGesture(tester.getCenter(first));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(20, 0));
    }
    await tester.pump();
    expect(tester.getCenter(first).dx, inExclusiveRange(405, 490));
    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.getCenter(first).dx, closeTo(400, 1));
  });

  testWidgets('stays at its value when the text size changes', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await show(tester, 20);
    for (final scale in [1.3, 2.0, 1.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      expect(middle(tester), closeTo(20, 0.01));
    }
    expect(chosen, isEmpty);
  });

  testWidgets('can be used with a keyboard and a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester, 1);
    final ruler = tester.getSemantics(find.bySemanticsLabel('Stay'));
    expect(
      ruler,
      isSemantics(
        label: 'Stay',
        value: '1 h',
        increasedValue: '5 h',
        hasIncreaseAction: true,
        hasDecreaseAction: false,
      ),
    );

    final stay = find.semantics.byLabel('Stay');
    tester.semantics.increase(stay);
    await tester.pumpAndSettle();
    tester.semantics.customAction(
      stay,
      const CustomSemanticsAction(label: '15 minutes later'),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(chosen, [5, 6, 7]);
    semantics.dispose();
  });
}
