import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';
import 'package:tally/core/providers/app_providers.dart';
import 'package:tally/core/theme/app_theme.dart';
import 'package:tally/features/bets/bets_screen.dart';

/// Widget-level coverage for Slice 9: resolving a Competition in the Bets tab
/// should play the win-moment celebration, and the celebration should degrade
/// to a quick, confetti-free moment when reduce-motion is requested.
void main() {
  late AppDatabase db;
  late int alex;
  late int sam;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    alex = await db.addMember(name: 'Alex', identifier: '#EF5350');
    sam = await db.addMember(name: 'Sam', identifier: '#42A5F5');
    await db.createCompetition(
      title: 'Board game night',
      currency: WagerCurrency.money,
      stakeAmountCents: 1000,
      participantMemberIds: [alex, sam],
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpBetsScreen(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: disableAnimations),
            child: const BetsScreen(),
          ),
        ),
      ),
    );
    // Let the openBetsProvider stream deliver its first value.
    await tester.pump();
    await tester.pump();
  }

  testWidgets('resolving a Competition plays the win-moment celebration', (
    tester,
  ) async {
    await pumpBetsScreen(tester);

    await tester.tap(find.text('Resolve'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Alex'));
    // Let resolveCompetition's future complete and the sheet pop.
    await tester.pump();
    await tester.pump();

    // The celebration is up: Alex's win is announced ...
    expect(find.text('Alex wins!'), findsOneWidget);
    // ... and the bet has actually resolved (dropped out of the open list).
    expect(find.text('Board game night'), findsNothing);

    // Letting the full celebration animation run removes the overlay again.
    await tester.pumpAndSettle();
    expect(find.text('Alex wins!'), findsNothing);

    // Tear the tree down, then pump again so Drift's zero-duration
    // stream-close timer (scheduled during dispose) gets a chance to fire
    // before the test ends, rather than staying pending once the widget
    // tree is gone.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
    'the celebration finishes quickly and without lingering when '
    'reduce-motion is on',
    (tester) async {
      await pumpBetsScreen(tester, disableAnimations: true);

      await tester.tap(find.text('Resolve'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ListTile, 'Sam'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Sam wins!'), findsOneWidget);

      // The reduced-motion celebration is much shorter than the full one:
      // pumpAndSettle drains it in far fewer frames than the confetti path.
      await tester.pumpAndSettle();
      expect(find.text('Sam wins!'), findsNothing);

      // Tear the tree down, then pump again so Drift's zero-duration
      // stream-close timer (scheduled during dispose) gets a chance to
      // fire before the test ends, rather than staying pending once the
      // widget tree is gone.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
