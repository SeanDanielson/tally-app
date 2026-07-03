import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Data-layer tests for Slice 5: netting money debts pairwise on the Ledger
/// tab. Follows the harness in `test/core/database/database_test.dart`: a
/// real [AppDatabase] over an in-memory Drift executor, asserting on
/// observable query results (`getLedgerEntries`), not on internals.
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

  /// Resolves a two-person money competition so [loser] owes [winner]
  /// [amountCents], producing exactly one money debt row.
  Future<void> owe({
    required int loser,
    required int winner,
    required int amountCents,
  }) async {
    final betId = await db.createCompetition(
      title: 'Bet',
      currency: WagerCurrency.money,
      stakeAmountCents: amountCents,
      participantMemberIds: [loser, winner],
    );
    await db.resolveCompetition(betId: betId, winnerMemberId: winner);
  }

  group('money debt netting', () {
    test('a single money debt shows as-is', () async {
      await owe(loser: sam, winner: alex, amountCents: 1000);

      final entries = await db.getLedgerEntries();
      expect(entries.moneyBalances, hasLength(1));
      final balance = entries.moneyBalances.single;
      expect(balance.fromMember.id, sam);
      expect(balance.toMember.id, alex);
      expect(balance.amountCents, 1000);
    });

    test(
      'opposing debts between the same two people collapse into one net '
      'balance in the correct direction',
      () async {
        // Sam owes Alex $10, then Alex owes Sam $4 -> Sam owes Alex $6.
        await owe(loser: sam, winner: alex, amountCents: 1000);
        await owe(loser: alex, winner: sam, amountCents: 400);

        final entries = await db.getLedgerEntries();
        expect(entries.moneyBalances, hasLength(1));
        final balance = entries.moneyBalances.single;
        expect(balance.fromMember.id, sam);
        expect(balance.toMember.id, alex);
        expect(balance.amountCents, 600);
      },
    );

    test('nets across more than two money debts between the same pair', (
      () async {
        await owe(loser: sam, winner: alex, amountCents: 1000);
        await owe(loser: sam, winner: alex, amountCents: 500);
        await owe(loser: alex, winner: sam, amountCents: 200);

        final entries = await db.getLedgerEntries();
        expect(entries.moneyBalances, hasLength(1));
        final balance = entries.moneyBalances.single;
        expect(balance.fromMember.id, sam);
        expect(balance.toMember.id, alex);
        expect(balance.amountCents, 1300);
      }),
    );

    test(
      'a fully offsetting pair of money debts nets to zero and shows no '
      'balance',
      () async {
        await owe(loser: sam, winner: alex, amountCents: 1000);
        await owe(loser: alex, winner: sam, amountCents: 1000);

        final entries = await db.getLedgerEntries();
        expect(entries.moneyBalances, isEmpty);
      },
    );

    test('keeps separate pairs of members independent', () async {
      await owe(loser: sam, winner: alex, amountCents: 1000);
      await owe(loser: robin, winner: alex, amountCents: 300);

      final entries = await db.getLedgerEntries();
      expect(entries.moneyBalances, hasLength(2));
      final byDebtor = {
        for (final b in entries.moneyBalances) b.fromMember.id: b,
      };
      expect(byDebtor[sam]!.toMember.id, alex);
      expect(byDebtor[sam]!.amountCents, 1000);
      expect(byDebtor[robin]!.toMember.id, alex);
      expect(byDebtor[robin]!.amountCents, 300);
    });
  });

  group('non-money debts stay discrete', () {
    test('chore and favor debts are never netted, even against each other', (
      () async {
        final choreBetId = await db.createCompetition(
          title: 'Dishes bet',
          currency: WagerCurrency.chore,
          stakeText: 'does the dishes',
          participantMemberIds: [alex, sam],
        );
        await db.resolveCompetition(betId: choreBetId, winnerMemberId: sam);

        final favorBetId = await db.createCompetition(
          title: 'Favor bet',
          currency: WagerCurrency.favor,
          stakeText: 'drives to the airport',
          participantMemberIds: [alex, sam],
        );
        await db.resolveCompetition(betId: favorBetId, winnerMemberId: sam);

        final entries = await db.getLedgerEntries();
        expect(entries.moneyBalances, isEmpty);
        expect(entries.nonMoneyDebts, hasLength(2));
        expect(
          entries.nonMoneyDebts.every((d) => d.fromMember.id == alex),
          isTrue,
        );
        expect(
          entries.nonMoneyDebts.every((d) => d.toMember.id == sam),
          isTrue,
        );
        final stakeTexts = entries.nonMoneyDebts
            .map((d) => d.debt.stakeText)
            .toSet();
        expect(stakeTexts, {'does the dishes', 'drives to the airport'});
      }),
    );

    test('money debts are netted while non-money debts stay discrete side '
        'by side', () async {
      await owe(loser: sam, winner: alex, amountCents: 1000);
      await owe(loser: alex, winner: sam, amountCents: 400);

      final choreBetId = await db.createCompetition(
        title: 'Dishes bet',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes',
        participantMemberIds: [alex, robin],
      );
      await db.resolveCompetition(betId: choreBetId, winnerMemberId: robin);

      final entries = await db.getLedgerEntries();

      expect(entries.moneyBalances, hasLength(1));
      expect(entries.moneyBalances.single.fromMember.id, sam);
      expect(entries.moneyBalances.single.toMember.id, alex);
      expect(entries.moneyBalances.single.amountCents, 600);

      expect(entries.nonMoneyDebts, hasLength(1));
      expect(entries.nonMoneyDebts.single.fromMember.id, alex);
      expect(entries.nonMoneyDebts.single.toMember.id, robin);
      expect(entries.nonMoneyDebts.single.debt.stakeText, 'does the dishes');
    });

    test('watchLedgerEntries reflects the same netting as a live stream', (
      () async {
        await owe(loser: sam, winner: alex, amountCents: 1000);
        await owe(loser: alex, winner: sam, amountCents: 1000);

        final entries = await db.watchLedgerEntries().first;
        expect(entries.moneyBalances, isEmpty);
        expect(entries.isEmpty, isTrue);
      }),
    );
  });
}
