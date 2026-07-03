import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Data-layer tests for Slice 6: settling debts and the history log. Follows
/// the harness in `test/core/database/database_test.dart`: a real
/// [AppDatabase] over an in-memory Drift executor, asserting on observable
/// query results.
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

  group('settleDebt — discrete chore/favor debt', () {
    test('removes the debt from the active ledger', () async {
      final betId = await db.createCompetition(
        title: 'Loser does dishes',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes for 3 days',
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: betId, winnerMemberId: sam);
      final debt = (await db.getOutstandingDebts()).single;

      final rowsAffected = await db.settleDebt(debt.debt.id);

      expect(rowsAffected, 1);
      expect(await db.getOutstandingDebts(), isEmpty);
    });

    test(
      'retains the settled debt in history rather than deleting it',
      () async {
        final betId = await db.createCompetition(
          title: 'Loser does dishes',
          currency: WagerCurrency.favor,
          stakeText: 'drives to the airport',
          participantMemberIds: [alex, sam],
        );
        await db.resolveCompetition(betId: betId, winnerMemberId: sam);
        final debt = (await db.getOutstandingDebts()).single;

        await db.settleDebt(debt.debt.id);

        final history = await db.getSettledDebts();
        expect(history, hasLength(1));
        expect(history.single.debt.id, debt.debt.id);
        expect(history.single.debt.stakeText, 'drives to the airport');
        expect(history.single.debt.settledAt, isNotNull);
        expect(history.single.fromMember.id, alex);
        expect(history.single.toMember.id, sam);
      },
    );

    test('does not affect other outstanding debts', () async {
      final firstBet = await db.createCompetition(
        title: 'Dishes',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes',
        participantMemberIds: [alex, sam],
      );
      final secondBet = await db.createCompetition(
        title: 'Laundry',
        currency: WagerCurrency.chore,
        stakeText: 'does the laundry',
        participantMemberIds: [alex, robin],
      );
      await db.resolveCompetition(betId: firstBet, winnerMemberId: sam);
      await db.resolveCompetition(betId: secondBet, winnerMemberId: robin);
      final debts = await db.getOutstandingDebts();
      final toSettle = debts.firstWhere((d) => d.toMember.id == sam);

      await db.settleDebt(toSettle.debt.id);

      final remaining = await db.getOutstandingDebts();
      expect(remaining, hasLength(1));
      expect(remaining.single.toMember.id, robin);
    });

    test('is a no-op on an already-settled debt', () async {
      final betId = await db.createCompetition(
        title: 'Dishes',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes',
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: betId, winnerMemberId: sam);
      final debt = (await db.getOutstandingDebts()).single;
      await db.settleDebt(debt.debt.id);

      final rowsAffected = await db.settleDebt(debt.debt.id);

      expect(rowsAffected, 0);
      expect(await db.getSettledDebts(), hasLength(1));
    });

    test('is a no-op on an unknown debt id', () async {
      final rowsAffected = await db.settleDebt(999);
      expect(rowsAffected, 0);
    });
  });

  group('settleMoneyBetween — a whole netted money balance', () {
    test('clears every money debt between the two people at once', () async {
      // Alex owes Sam from one bet, and (in the other direction) Sam owes
      // Alex from another — both are "the money debts between the two"
      // that a future net balance would be built from.
      final firstBet = await db.createCompetition(
        title: 'Poker night',
        currency: WagerCurrency.money,
        stakeAmountCents: 2000,
        participantMemberIds: [alex, sam],
      );
      final secondBet = await db.createCompetition(
        title: 'Bowling',
        currency: WagerCurrency.money,
        stakeAmountCents: 500,
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: firstBet, winnerMemberId: sam);
      await db.resolveCompetition(betId: secondBet, winnerMemberId: alex);
      expect(await db.getOutstandingDebts(), hasLength(2));

      final settledCount = await db.settleMoneyBetween(
        memberAId: alex,
        memberBId: sam,
      );

      expect(settledCount, 2);
      expect(await db.getOutstandingDebts(), isEmpty);
      expect(await db.getSettledDebts(), hasLength(2));
    });

    test('leaves money debts with a third person untouched', () async {
      final betWithSam = await db.createCompetition(
        title: 'Poker night',
        currency: WagerCurrency.money,
        stakeAmountCents: 2000,
        participantMemberIds: [alex, sam],
      );
      final betWithRobin = await db.createCompetition(
        title: 'Darts',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        participantMemberIds: [alex, robin],
      );
      await db.resolveCompetition(betId: betWithSam, winnerMemberId: sam);
      await db.resolveCompetition(betId: betWithRobin, winnerMemberId: robin);

      final settledCount = await db.settleMoneyBetween(
        memberAId: alex,
        memberBId: sam,
      );

      expect(settledCount, 1);
      final remaining = await db.getOutstandingDebts();
      expect(remaining, hasLength(1));
      expect(remaining.single.toMember.id, robin);
    });

    test('leaves a chore/favor debt between the same pair untouched', () async {
      final moneyBet = await db.createCompetition(
        title: 'Poker night',
        currency: WagerCurrency.money,
        stakeAmountCents: 2000,
        participantMemberIds: [alex, sam],
      );
      final choreBet = await db.createCompetition(
        title: 'Dishes bet',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes',
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: moneyBet, winnerMemberId: sam);
      await db.resolveCompetition(betId: choreBet, winnerMemberId: sam);

      final settledCount = await db.settleMoneyBetween(
        memberAId: alex,
        memberBId: sam,
      );

      expect(settledCount, 1);
      final remaining = await db.getOutstandingDebts();
      expect(remaining, hasLength(1));
      expect(remaining.single.debt.currency, WagerCurrency.chore);
    });

    test('is a no-op when there is nothing owed between the pair', () async {
      final settledCount = await db.settleMoneyBetween(
        memberAId: alex,
        memberBId: sam,
      );
      expect(settledCount, 0);
    });
  });

  group('active ledger vs. history', () {
    test('watchOutstandingDebts excludes settled debts', () async {
      final betId = await db.createCompetition(
        title: 'Dishes',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes',
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: betId, winnerMemberId: sam);
      final debt = (await db.getOutstandingDebts()).single;

      await db.settleDebt(debt.debt.id);

      expect(await db.watchOutstandingDebts().first, isEmpty);
    });

    test('watchSettledDebts surfaces settled debts', () async {
      final betId = await db.createCompetition(
        title: 'Dishes',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes',
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: betId, winnerMemberId: sam);
      final debt = (await db.getOutstandingDebts()).single;

      await db.settleDebt(debt.debt.id);

      final history = await db.watchSettledDebts().first;
      expect(history, hasLength(1));
      expect(history.single.debt.id, debt.debt.id);
    });
  });
}
