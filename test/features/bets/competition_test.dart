import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Data-layer tests for Slice 3: creating a Competition bet and reading it back
/// as an open bet, for each wager currency. Follows the harness in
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

  group('Competition create — money', () {
    test('creates a live open bet with a numeric amount', () async {
      final id = await db.createCompetition(
        title: 'Board game night',
        currency: WagerCurrency.money,
        stakeAmountCents: 1000,
        participantMemberIds: [alex, sam, robin],
      );

      final open = await db.getOpenBets();
      expect(open, hasLength(1));
      final entry = open.single;
      expect(entry.bet.id, id);
      expect(entry.bet.title, 'Board game night');
      expect(entry.bet.type, BetType.competition);
      expect(entry.bet.currency, WagerCurrency.money);
      expect(entry.bet.status, BetStatus.open);
      expect(entry.bet.stakeAmountCents, 1000);
      expect(entry.bet.stakeText, isNull);
      expect(
        entry.participants.map((m) => m.name),
        containsAll(['Alex', 'Sam', 'Robin']),
      );
    });

    test('rejects a money bet with no positive amount', () async {
      expect(
        () => db.createCompetition(
          title: 'Bad money bet',
          currency: WagerCurrency.money,
          participantMemberIds: [alex, sam],
        ),
        throwsArgumentError,
      );
      expect(await db.getOpenBets(), isEmpty);
    });
  });

  group('Competition create — chore', () {
    test('creates a live open bet with a free-text stake', () async {
      await db.createCompetition(
        title: 'Loser does dishes',
        currency: WagerCurrency.chore,
        stakeText: 'does the dishes for 3 days',
        participantMemberIds: [alex, sam],
      );

      final entry = (await db.getOpenBets()).single;
      expect(entry.bet.currency, WagerCurrency.chore);
      expect(entry.bet.stakeText, 'does the dishes for 3 days');
      expect(entry.bet.stakeAmountCents, isNull);
      expect(entry.participants.map((m) => m.name), containsAll(['Alex', 'Sam']));
    });

    test('trims the free-text stake and rejects an empty one', () async {
      await db.createCompetition(
        title: 'Chore bet',
        currency: WagerCurrency.chore,
        stakeText: '  picks the movie  ',
        participantMemberIds: [alex, sam],
      );
      expect((await db.getOpenBets()).single.bet.stakeText, 'picks the movie');

      expect(
        () => db.createCompetition(
          title: 'Empty chore',
          currency: WagerCurrency.chore,
          stakeText: '   ',
          participantMemberIds: [alex, sam],
        ),
        throwsArgumentError,
      );
    });
  });

  group('Competition create — favor', () {
    test('creates a live open bet with a free-text stake', () async {
      await db.createCompetition(
        title: 'Favor bet',
        currency: WagerCurrency.favor,
        stakeText: 'owes a ride to the airport',
        participantMemberIds: [alex, robin],
      );

      final entry = (await db.getOpenBets()).single;
      expect(entry.bet.currency, WagerCurrency.favor);
      expect(entry.bet.stakeText, 'owes a ride to the airport');
      expect(entry.bet.stakeAmountCents, isNull);
    });
  });

  group('Competition create — validation', () {
    test('requires a non-empty title', () async {
      expect(
        () => db.createCompetition(
          title: '   ',
          currency: WagerCurrency.chore,
          stakeText: 'something',
          participantMemberIds: [alex, sam],
        ),
        throwsArgumentError,
      );
    });

    test('requires at least two participants', () async {
      expect(
        () => db.createCompetition(
          title: 'Solo bet',
          currency: WagerCurrency.chore,
          stakeText: 'something',
          participantMemberIds: [alex],
        ),
        throwsArgumentError,
      );
    });
  });

  group('Open bets list', () {
    test('lists all open bets, newest first', () async {
      await db.createCompetition(
        title: 'First',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        participantMemberIds: [alex, sam],
      );
      await db.createCompetition(
        title: 'Second',
        currency: WagerCurrency.money,
        stakeAmountCents: 500,
        participantMemberIds: [sam, robin],
      );

      final titles = (await db.getOpenBets()).map((e) => e.bet.title).toList();
      expect(titles, ['Second', 'First']);
    });

    test('watchOpenBets emits the current open bets and tracks new ones',
        () async {
      expect(await db.watchOpenBets().first, isEmpty);

      await db.createCompetition(
        title: 'Game night',
        currency: WagerCurrency.money,
        stakeAmountCents: 2000,
        participantMemberIds: [alex, sam],
      );

      final next = await db.watchOpenBets().first;
      expect(next, hasLength(1));
      expect(next.single.bet.title, 'Game night');
      expect(next.single.participants, hasLength(2));
    });

    test('keeps each bet\'s participants distinct', () async {
      await db.createCompetition(
        title: 'A',
        currency: WagerCurrency.chore,
        stakeText: 'dishes',
        participantMemberIds: [alex, sam],
      );
      await db.createCompetition(
        title: 'B',
        currency: WagerCurrency.chore,
        stakeText: 'laundry',
        participantMemberIds: [alex, sam, robin],
      );

      final open = await db.getOpenBets();
      final byTitle = {for (final e in open) e.bet.title: e.participants.length};
      expect(byTitle['A'], 2);
      expect(byTitle['B'], 3);
    });
  });
}
