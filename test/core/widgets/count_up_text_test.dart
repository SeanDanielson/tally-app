import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/widgets/count_up_text.dart';

/// Coverage for the count-up number animation used by the Ledger and
/// Standings tabs: it should land on the right value, animate through
/// intermediate ones while doing so, and skip the animation entirely under
/// reduce-motion.
void main() {
  Widget host(int value, {bool disableAnimations = false}) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Scaffold(
          body: CountUpText(value: value, format: (n) => 'Count: $n'),
        ),
      ),
    );
  }

  testWidgets('shows the target value once settled', (tester) async {
    await tester.pumpWidget(host(42));
    await tester.pumpAndSettle();
    expect(find.text('Count: 42'), findsOneWidget);
  });

  testWidgets('animates through intermediate values when the value changes', (
    tester,
  ) async {
    await tester.pumpWidget(host(0));
    await tester.pumpAndSettle();
    expect(find.text('Count: 0'), findsOneWidget);

    await tester.pumpWidget(host(100));
    // Partway through the animation the displayed number should be neither
    // the old value nor the new one yet.
    await tester.pump(const Duration(milliseconds: 300));
    final midText = tester.widget<Text>(find.byType(Text));
    final shown = int.parse(midText.data!.replaceFirst('Count: ', ''));
    expect(shown, greaterThan(0));
    expect(shown, lessThan(100));

    await tester.pumpAndSettle();
    expect(find.text('Count: 100'), findsOneWidget);
  });

  testWidgets('skips the animation under reduce-motion', (tester) async {
    await tester.pumpWidget(host(0, disableAnimations: true));
    await tester.pumpAndSettle();
    expect(find.text('Count: 0'), findsOneWidget);

    await tester.pumpWidget(host(100, disableAnimations: true));
    // No animation frames needed — the new value is there immediately.
    await tester.pump();
    expect(find.text('Count: 100'), findsOneWidget);
  });
}
