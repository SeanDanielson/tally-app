import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Data-layer tests for Slice 7: resolving a Proposition into a single
/// side-level debt and standings deltas for every member of both sides.
/// Follows the harness in `test/core/database/database_test.dart`: a real
/// [AppDatabase] over an in-memory Drift executor, asserting on observable
/// query results.
void main() {
  late AppDatabase db;
  late int alex;
  late int sam;
  late int robin;
  late int jo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    alex = await db.addMember(name: 'Alex', identifier: '#EF5350');
    sam = await db.addMember(name: 'Sam', identifier: '#42A5F5');
    robin = await db.addMember(name: 'Robin', identifier: '#66BB6A');
    jo = await db.addMember(name: 'Jo', identifier: '#FFC107');
  });

  tearDown(() async {
    await db.close();
  });

  group('resolveProposition — money', () {
    test(
        'records exactly one side-level debt: losing side owes winning side',
        () async {
      final betId = await db.createProposition(
        title: 'Will it rain on the BBQ?',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex, sam],
        sideBMemberIds: [robin, jo],
      );

      await db.resolveProposition(
        betId: betId,
        winningSide: PropositionSide.sideA,
      );

      final debts = await db.getOutstandingDebts();
      expect(debts, hasLength(1));
      final debt = debts.single;
      // Recorded once at the side level, not as per-person pairings.
      expect(debt.fromMember, isNull);
      expect(debt.toMember, isNull);
      expect(debt.debt.fromSideLabel, 'No');
      expect(debt.debt.toSideLabel, 'Yes');
      expect(debt.debt.stakeAmountCents, 1000);
      expect(debt.debt.betId, betId);
    });

    test('resolved bet no longer appears in the open list', () async {
      final betId = await db.createProposition(
        title: 'Will it rain on the BBQ?',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex],
        sideBMemberIds: [sam],
      );

      await db.resolveProposition(
        betId: betId,
        winningSide: PropositionSide.sideB,
      );

      expect(await db.getOpenBets(), isEmpty);
    });

    test('debt is queryable alongside a Competition debt in the same ledger',
        () async {
      final competitionId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.money,
        stakeAmountCents: 500,
        participantMemberIds: [alex, sam],
      );
      await db.resolveCompetition(betId: competitionId, winnerMemberId: alex);

      final propositionId = await db.createProposition(
        title: 'Will it rain?',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [robin],
        sideBMemberIds: [jo],
      );
      await db.resolveProposition(
        betId: propositionId,
        winningSide: PropositionSide.sideA,
      );

      final debts = await db.getOutstandingDebts();
      expect(debts, hasLength(2));
      // The Competition debt is per-person and settleable through the same
      // table/mechanism as the Proposition's side-level debt.
      final competitionDebt =
          debts.firstWhere((d) => d.debt.betId == competitionId);
      expect(competitionDebt.fromMember!.id, sam);
      expect(competitionDebt.toMember!.id, alex);
      final propositionDebt =
          debts.firstWhere((d) => d.debt.betId == propositionId);
      expect(propositionDebt.fromMember, isNull);
      expect(propositionDebt.debt.fromSideLabel, 'No');
      expect(propositionDebt.debt.toSideLabel, 'Yes');
    });
  });

  group('resolveProposition — chore/favor', () {
    test('carries the free-text stake onto the side-level debt', () async {
      final betId = await db.createProposition(
        title: 'Will the game go into overtime?',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes for a week',
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex],
        sideBMemberIds: [sam, robin],
      );

      await db.resolveProposition(
        betId: betId,
        winningSide: PropositionSide.sideB,
      );

      final debt = (await db.getOutstandingDebts()).single;
      expect(debt.debt.fromSideLabel, 'Yes');
      expect(debt.debt.toSideLabel, 'No');
      expect(debt.debt.stakeText, 'does the dishes for a week');
      expect(debt.debt.stakeAmountCents, isNull);
    });
  });

  group('resolveProposition — standings', () {
    test('credits every winning-side member a win and every losing-side '
        'member a loss', () async {
      final betId = await db.createProposition(
        title: 'Will it rain on the BBQ?',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex, sam],
        sideBMemberIds: [robin, jo],
      );

      await db.resolveProposition(
        betId: betId,
        winningSide: PropositionSide.sideA,
      );

      final standings = {for (final m in await db.getStandings()) m.id: m};
      expect(standings[alex]!.wins, 1);
      expect(standings[alex]!.losses, 0);
      expect(standings[sam]!.wins, 1);
      expect(standings[sam]!.losses, 0);
      expect(standings[robin]!.wins, 0);
      expect(standings[robin]!.losses, 1);
      expect(standings[jo]!.wins, 0);
      expect(standings[jo]!.losses, 1);
    });

    test('accumulates across multiple resolved propositions', () async {
      final first = await db.createProposition(
        title: 'Prediction 1',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex],
        sideBMemberIds: [sam],
      );
      final second = await db.createProposition(
        title: 'Prediction 2',
        currency: WagerCurrency.chore,
        stakeText: 'laundry',
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex],
        sideBMemberIds: [sam],
      );

      await db.resolveProposition(
        betId: first,
        winningSide: PropositionSide.sideA,
      );
      await db.resolveProposition(
        betId: second,
        winningSide: PropositionSide.sideA,
      );

      final winner = (await db.getStandings()).firstWhere((m) => m.id == alex);
      expect(winner.wins, 2);
      expect(winner.losses, 0);
      final loser = (await db.getStandings()).firstWhere((m) => m.id == sam);
      expect(loser.wins, 0);
      expect(loser.losses, 2);
    });
  });

  group('resolveProposition — validation', () {
    test('rejects resolving a Competition bet as a proposition', () async {
      final betId = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        participantMemberIds: [alex, sam],
      );

      expect(
        () => db.resolveProposition(
          betId: betId,
          winningSide: PropositionSide.sideA,
        ),
        throwsArgumentError,
      );
    });

    test('rejects resolving an already-resolved bet', () async {
      final betId = await db.createProposition(
        title: 'Will it rain?',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex],
        sideBMemberIds: [sam],
      );
      await db.resolveProposition(
        betId: betId,
        winningSide: PropositionSide.sideA,
      );

      expect(
        () => db.resolveProposition(
          betId: betId,
          winningSide: PropositionSide.sideB,
        ),
        throwsStateError,
      );
    });

    test('rejects an unknown bet id', () async {
      expect(
        () => db.resolveProposition(
          betId: 999,
          winningSide: PropositionSide.sideA,
        ),
        throwsArgumentError,
      );
    });
  });
}
