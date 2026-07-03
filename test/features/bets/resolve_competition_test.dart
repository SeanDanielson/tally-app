import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Data-layer tests for Slice 4: resolving a Competition into debts and
/// standings. Follows the harness in `test/core/database/database_test.dart`:
/// a real [AppDatabase] over an in-memory Drift executor, asserting on
/// observable query results.
void main() {
  late AppDatabase db;
  late int alex;
  late int sam;
  late int robin;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    alex = await db.addMember(name: 'Alex', identifier: '#EF5350');
    sam = await db.addMember(name: 'Sam', identifier: '#42A5F5');
    robin = await db.addMember(name: 'Robin', identifier: '#66BB6A');
  });

  tearDown(() async {
    await db.close();
  });

  group('resolveCompetition — money', () {
    test('each loser owes the stake to the winner', () async {
      final betId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        participantMemberIds: [alex, sam, robin],
      );

      await db.resolveCompetition(betId: betId, winnerMemberId: alex);

      final debts = await db.getOutstandingDebts();
      expect(debts, hasLength(2));
      final byLoser = {for (final d in debts) d.fromMember!.id: d};
      expect(byLoser[sam]!.toMember!.id, alex);
      expect(byLoser[sam]!.debt.stakeAmountCents, 1000);
      expect(byLoser[robin]!.toMember!.id, alex);
      expect(byLoser[robin]!.debt.stakeAmountCents, 1000);
    });

    test('resolved bet no longer appears in the open list', () async {
      final betId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        participantMemberIds: [alex, sam],
      );

      await db.resolveCompetition(betId: betId, winnerMemberId: alex);

      expect(await db.getOpenBets(), isEmpty);
    });
  });

  group('resolveCompetition — chore/favor', () {
    test('carries the free-text stake onto the debt', () async {
      final betId = await db.createCompetition(
        title: 'Loser does dishes',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes for 3 days',
        participantMemberIds: [alex, sam],
      );

      await db.resolveCompetition(betId: betId, winnerMemberId: sam);

      final debt = (await db.getOutstandingDebts()).single;
      expect(debt.fromMember!.id, alex);
      expect(debt.toMember!.id, sam);
      expect(debt.debt.stakeText, 'does the dishes for 3 days');
      expect(debt.debt.stakeAmountCents, isNull);
    });
  });

  group('resolveCompetition — standings', () {
    test('credits the winner a win and every loser a loss', () async {
      final betId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        participantMemberIds: [alex, sam, robin],
      );

      await db.resolveCompetition(betId: betId, winnerMemberId: robin);

      final standings = {
        for (final m in await db.getStandings()) m.id: m,
      };
      expect(standings[robin]!.wins, 1);
      expect(standings[robin]!.losses, 0);
      expect(standings[alex]!.wins, 0);
      expect(standings[alex]!.losses, 1);
      expect(standings[sam]!.wins, 0);
      expect(standings[sam]!.losses, 1);
    });

    test('accumulates across multiple resolved bets', () async {
      final first = await db.createCompetition(
        title: 'Game 1',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        participantMemberIds: [alex, sam],
      );
      final second = await db.createCompetition(
        title: 'Game 2',
        currency: WagerCurrency.chore,
        stakeText: 'laundry',
        participantMemberIds: [alex, sam],
      );

      await db.resolveCompetition(betId: first, winnerMemberId: alex);
      await db.resolveCompetition(betId: second, winnerMemberId: alex);

      final winner = (await db.getStandings()).firstWhere((m) => m.id == alex);
      expect(winner.wins, 2);
      expect(winner.losses, 0);
    });

    test('watchStandings orders by wins descending', () async {
      final betId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        participantMemberIds: [alex, sam, robin],
      );

      await db.resolveCompetition(betId: betId, winnerMemberId: sam);

      final ordered = await db.watchStandings().first;
      expect(ordered.first.id, sam);
    });
  });

  group('resolveCompetition — validation', () {
    test('rejects a winner who is not a participant', () async {
      final outsider = await db.addMember(name: 'Jo', identifier: '#FFC107');
      final betId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        participantMemberIds: [alex, sam],
      );

      expect(
        () => db.resolveCompetition(betId: betId, winnerMemberId: outsider),
        throwsArgumentError,
      );
    });

    test('rejects resolving an already-resolved bet', () async {
      final betId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: betId, winnerMemberId: alex);

      expect(
        () => db.resolveCompetition(betId: betId, winnerMemberId: sam),
        throwsStateError,
      );
    });

    test('rejects an unknown bet id', () async {
      expect(
        () => db.resolveCompetition(betId: 999, winnerMemberId: alex),
        throwsArgumentError,
      );
    });
  });
}
