import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Data-layer tests for Slice 7: creating a Proposition bet and reading it
/// back as an open bet, for each wager currency. Follows the harness in
/// `test/core/database/database_test.dart`: a real [AppDatabase] over an
/// in-memory Drift executor, asserting on observable query results.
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

  group('Proposition create — money', () {
    test('creates a live open bet with sides and a numeric amount', () async {
      final id = await db.createProposition(
        title: 'Will it rain on the BBQ?',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex],
        sideBMemberIds: [sam, robin],
      );

      final open = await db.getOpenBets();
      expect(open, hasLength(1));
      final entry = open.single;
      expect(entry.bet.id, id);
      expect(entry.bet.title, 'Will it rain on the BBQ?');
      expect(entry.bet.type, BetType.proposition);
      expect(entry.bet.currency, WagerCurrency.money);
      expect(entry.bet.status, BetStatus.open);
      expect(entry.bet.stakeAmountCents, 1000);
      expect(entry.bet.stakeText, isNull);
      expect(entry.bet.sideALabel, 'Yes');
      expect(entry.bet.sideBLabel, 'No');
      expect(
        entry.participants.map((m) => m.name),
        containsAll(['Alex', 'Sam', 'Robin']),
      );
      expect(entry.sides[alex], PropositionSide.sideA);
      expect(entry.sides[sam], PropositionSide.sideB);
      expect(entry.sides[robin], PropositionSide.sideB);
    });

    test('rejects a money bet with no positive amount', () async {
      expect(
        () => db.createProposition(
          title: 'Bad money proposition',
          currency: WagerCurrency.money,
          sideALabel: 'Yes',
          sideBLabel: 'No',
          sideAMemberIds: [alex],
          sideBMemberIds: [sam],
        ),
        throwsArgumentError,
      );
      expect(await db.getOpenBets(), isEmpty);
    });
  });

  group('Proposition create — chore/favor', () {
    test('creates a live open bet with a free-text stake', () async {
      await db.createProposition(
        title: 'Will the game go into overtime?',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes for 3 days',
        sideALabel: 'Yes',
        sideBLabel: 'No',
        sideAMemberIds: [alex, sam],
        sideBMemberIds: [robin],
      );

      final entry = (await db.getOpenBets()).single;
      expect(entry.bet.currency, WagerCurrency.chore);
      expect(entry.bet.stakeText, 'does the dishes for 3 days');
      expect(entry.bet.stakeAmountCents, isNull);
    });

    test('trims side labels and rejects an empty one', () async {
      await db.createProposition(
        title: 'Trimmed labels',
        currency: WagerCurrency.favor,
        stakeText: 'owes a ride',
        sideALabel: '  Yes  ',
        sideBLabel: '  No  ',
        sideAMemberIds: [alex],
        sideBMemberIds: [sam],
      );
      final entry = (await db.getOpenBets()).single;
      expect(entry.bet.sideALabel, 'Yes');
      expect(entry.bet.sideBLabel, 'No');

      expect(
        () => db.createProposition(
          title: 'Empty label',
          currency: WagerCurrency.favor,
          stakeText: 'owes a ride',
          sideALabel: '   ',
          sideBLabel: 'No',
          sideAMemberIds: [alex],
          sideBMemberIds: [sam],
        ),
        throwsArgumentError,
      );
    });
  });

  group('Proposition create — validation', () {
    test('requires a non-empty title', () async {
      expect(
        () => db.createProposition(
          title: '   ',
          currency: WagerCurrency.chore,
          stakeText: 'something',
          sideALabel: 'Yes',
          sideBLabel: 'No',
          sideAMemberIds: [alex],
          sideBMemberIds: [sam],
        ),
        throwsArgumentError,
      );
    });

    test('requires at least one participant on each side', () async {
      expect(
        () => db.createProposition(
          title: 'One-sided',
          currency: WagerCurrency.chore,
          stakeText: 'something',
          sideALabel: 'Yes',
          sideBLabel: 'No',
          sideAMemberIds: [],
          sideBMemberIds: [sam],
        ),
        throwsArgumentError,
      );
      expect(
        () => db.createProposition(
          title: 'One-sided',
          currency: WagerCurrency.chore,
          stakeText: 'something',
          sideALabel: 'Yes',
          sideBLabel: 'No',
          sideAMemberIds: [alex],
          sideBMemberIds: [],
        ),
        throwsArgumentError,
      );
    });

    test('rejects a member assigned to both sides', () async {
      expect(
        () => db.createProposition(
          title: 'Double booked',
          currency: WagerCurrency.chore,
          stakeText: 'something',
          sideALabel: 'Yes',
          sideBLabel: 'No',
          sideAMemberIds: [alex, sam],
          sideBMemberIds: [sam, robin],
        ),
        throwsArgumentError,
      );
    });
  });
}
