import 'package:drift/drift.dart';

part 'database.g.dart';

/// The two shapes a bet can take. A [competition] is several players with one
/// eventual winner (e.g. board game night); a [proposition] is people taking
/// sides on an outcome (e.g. "will it rain?").
enum BetType { competition, proposition }

/// The two sides of a Proposition bet. A participant is assigned to exactly
/// one; resolution declares one the winner and the other the loser. The
/// side's human-readable name (e.g. "Yes"/"No") lives on the [Bets] row as
/// [Bets.sideALabel]/[Bets.sideBLabel] — this enum only distinguishes which
/// one a participant or a debt refers to.
enum PropositionSide { sideA, sideB }

/// What a bet is wagered in. [money] stakes carry a numeric amount; [chore] and
/// [favor] stakes are free text ("does the dishes for 3 days").
enum WagerCurrency { chore, favor, money }

/// A bet is [open] until it is resolved. Resolution (and the [resolved] state
/// having consequences) lands in a later slice; every bet starts open.
enum BetStatus { open, resolved }

/// Stores a [BetType] as its enum name, so the stored value is readable and
/// stable under enum reordering (unlike an index-based encoding).
class BetTypeConverter extends TypeConverter<BetType, String> {
  const BetTypeConverter();
  @override
  BetType fromSql(String fromDb) => BetType.values.byName(fromDb);
  @override
  String toSql(BetType value) => value.name;
}

/// Stores a [WagerCurrency] as its enum name.
class WagerCurrencyConverter extends TypeConverter<WagerCurrency, String> {
  const WagerCurrencyConverter();
  @override
  WagerCurrency fromSql(String fromDb) => WagerCurrency.values.byName(fromDb);
  @override
  String toSql(WagerCurrency value) => value.name;
}

/// Stores a [BetStatus] as its enum name.
class BetStatusConverter extends TypeConverter<BetStatus, String> {
  const BetStatusConverter();
  @override
  BetStatus fromSql(String fromDb) => BetStatus.values.byName(fromDb);
  @override
  String toSql(BetStatus value) => value.name;
}

/// Parses a stored proposition-side token (a [PropositionSide]'s enum name)
/// back into the enum, or null if the column itself is null — the case for
/// every Competition participant/debt, which has no notion of "side".
PropositionSide? propositionSideFromDb(String? value) =>
    value == null ? null : PropositionSide.values.byName(value);

/// A minimal key/value store.
///
/// In the walking skeleton this exists only to prove the full persistence
/// thread end to end (write a value, read it back, survive an app restart).
/// Feature tables (bets, debts, …) arrive in later slices.
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// A person in the household roster.
///
/// Every bet, debt, and standing attaches to a member. A member has a display
/// [name] and a single distinguishing [identifier] — a colour hex or an emoji
/// — so people can be told apart at a glance. There is deliberately no roster
/// size cap. Rows are never given meaning by their [createdAt]; it exists only
/// to give the roster a stable, insertion-order sort.
class Members extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get identifier => text()();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// All-time bets won. Incremented when a resolved Competition names this
  /// member the winner, or a resolved Proposition names their side the
  /// winner. Decremented again if that resolution is ever undone.
  IntColumn get wins => integer().withDefault(const Constant(0))();

  /// All-time bets lost. Incremented for every other Competition participant,
  /// or every member of a Proposition's losing side, when a bet resolves.
  IntColumn get losses => integer().withDefault(const Constant(0))();
}

/// A bet: something wagered between household members.
///
/// A bet has a [title], a [type] (competition or proposition), a wager
/// [currency], a stake, and a [status]. The stake is split across two nullable
/// columns because it takes two shapes: a [money] stake is a whole-cent amount
/// in [stakeAmountCents]; a [chore]/[favor] stake is the free text in
/// [stakeText]. Exactly one is populated, per the [currency]. Participants live
/// in [BetParticipants]. A bet is live the moment it is created — there is no
/// accept/join step — and starts [BetStatus.open].
///
/// A Proposition additionally carries [sideALabel]/[sideBLabel] — the free-text
/// names of its two sides (e.g. "Yes"/"No"), null for a Competition.
class Bets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get type => text().map(const BetTypeConverter())();
  TextColumn get currency => text().map(const WagerCurrencyConverter())();

  /// Free-text stake for a chore/favor bet; null for a money bet.
  TextColumn get stakeText => text().nullable()();

  /// Whole-cent stake amount for a money bet; null for a chore/favor bet.
  /// Cents (not a floating dollar amount) so ledger totals stay exact.
  IntColumn get stakeAmountCents => integer().nullable()();

  /// The [PropositionSide.sideA] label (e.g. "Yes"). Null for a Competition.
  TextColumn get sideALabel => text().nullable()();

  /// The [PropositionSide.sideB] label (e.g. "No"). Null for a Competition.
  TextColumn get sideBLabel => text().nullable()();

  TextColumn get status =>
      text().map(const BetStatusConverter()).withDefault(const Constant('open'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Join row linking a [Bets] row to a participating [Members] row. A bet has
/// one of these per participant. For a Competition this is simply the field of
/// players ([side] is null); for a Proposition, [side] names which of the
/// bet's two sides this participant is on.
class BetParticipants extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get betId => integer()();
  IntColumn get memberId => integer()();

  /// The stored enum name of a [PropositionSide], or null for a Competition
  /// participant. Kept as a plain column (rather than a [TypeConverter]) since
  /// converters over a nullable column add ceremony this simple flag doesn't
  /// need; [propositionSideFromDb] does the parsing where it's read.
  TextColumn get side => text().nullable()();
}

/// A bet together with its participating members — the shape the Bets tab reads
/// to list open bets. Kept as a plain read model so the UI never has to stitch
/// the join together itself. For a Proposition, [sides] maps each participant's
/// member id to the [PropositionSide] they're on; it's empty for a Competition.
class BetWithParticipants {
  BetWithParticipants({
    required this.bet,
    required this.participants,
    required this.sides,
  });

  final Bet bet;
  final List<Member> participants;
  final Map<int, PropositionSide> sides;
}

/// A debt created by resolving a bet.
///
/// A Competition debt is per-person: [fromMemberId] owes [toMemberId], with
/// [fromSideLabel]/[toSideLabel] left null. A Proposition debt is recorded
/// once at the side level — the losing side owes the winning side — so
/// instead [fromMemberId]/[toMemberId] are null and [fromSideLabel] /
/// [toSideLabel] carry the losing/winning side's label. Either shape carries
/// the same stake ([stakeAmountCents] for money, [stakeText] for chore/favor).
/// Ledger netting and settling are later slices; for now every debt is a flat,
/// outstanding line item.
class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get betId => integer()();
  IntColumn get fromMemberId => integer().nullable()();
  IntColumn get toMemberId => integer().nullable()();
  TextColumn get fromSideLabel => text().nullable()();
  TextColumn get toSideLabel => text().nullable()();
  TextColumn get currency => text().map(const WagerCurrencyConverter())();
  TextColumn get stakeText => text().nullable()();
  IntColumn get stakeAmountCents => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// A debt paired with the members on each side — the shape the Ledger tab
/// reads. [fromMember]/[toMember] are null for a side-level Proposition debt;
/// [debt.fromSideLabel]/[debt.toSideLabel] name the sides instead.
class DebtWithMembers {
  DebtWithMembers({
    required this.debt,
    required this.fromMember,
    required this.toMember,
  });

  final Debt debt;
  final Member? fromMember;
  final Member? toMember;
}

/// The on-device Drift database.
///
/// The [QueryExecutor] is injected so the app can hand in a real on-device
/// connection while tests hand in an ephemeral in-memory one. This is the
/// single seam every future data-layer test drives against.
@DriftDatabase(tables: [AppMeta, Members, Bets, BetParticipants, Debts])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(members);
      }
      if (from < 3) {
        await m.createTable(bets);
        await m.createTable(betParticipants);
      }
      if (from < 4) {
        await m.addColumn(members, members.wins);
        await m.addColumn(members, members.losses);
        await m.createTable(debts);
      }
      if (from < 5) {
        await m.addColumn(bets, bets.sideALabel);
        await m.addColumn(bets, bets.sideBLabel);
        await m.addColumn(betParticipants, betParticipants.side);
        // fromMemberId/toMemberId become nullable and fromSideLabel/
        // toSideLabel are new; rebuild the table against the current
        // definition rather than trying to relax a NOT NULL constraint
        // in place (SQLite has no ALTER COLUMN for that).
        await m.alterTable(
          TableMigration(
            debts,
            newColumns: [debts.fromSideLabel, debts.toSideLabel],
          ),
        );
      }
    },
  );

  /// Returns the stored string for [key], or `null` if it has never been set.
  Future<String?> getMeta(String key) {
    return (select(appMeta)..where((row) => row.key.equals(key)))
        .map((row) => row.value)
        .getSingleOrNull();
  }

  /// Inserts or overwrites the value for [key].
  Future<void> setMeta(String key, String value) {
    return into(appMeta).insertOnConflictUpdate(
      AppMetaCompanion.insert(key: key, value: value),
    );
  }

  // --- Roster ---------------------------------------------------------------

  /// A live, insertion-ordered stream of the whole roster. Riverpod turns this
  /// into reactive UI: any add/rename/remove re-emits automatically.
  Stream<List<Member>> watchMembers() {
    return (select(members)
          ..orderBy([(m) => OrderingTerm(expression: m.createdAt)]))
        .watch();
  }

  /// One-shot read of the roster, insertion-ordered. Useful in tests and where
  /// a snapshot (not a stream) is wanted.
  Future<List<Member>> getMembers() {
    return (select(members)
          ..orderBy([(m) => OrderingTerm(expression: m.createdAt)]))
        .get();
  }

  /// Adds a member and returns the generated row id. [name] is trimmed;
  /// [identifier] is the colour/emoji token used to tell people apart.
  Future<int> addMember({required String name, required String identifier}) {
    return into(members).insert(
      MembersCompanion.insert(name: name.trim(), identifier: identifier),
    );
  }

  /// Updates the member with [id]. Pass [name] to rename, [identifier] to
  /// change their colour/emoji, or both — it is one write either way. Returns
  /// the number of rows changed (0 if no such member).
  Future<int> updateMember(int id, {String? name, String? identifier}) {
    return (update(members)..where((m) => m.id.equals(id))).write(
      MembersCompanion(
        name: name == null ? const Value.absent() : Value(name.trim()),
        identifier:
            identifier == null ? const Value.absent() : Value(identifier),
      ),
    );
  }

  /// Removes the member with [id]. Returns the number of rows deleted.
  Future<int> removeMember(int id) {
    return (delete(members)..where((m) => m.id.equals(id))).go();
  }

  // --- Bets -----------------------------------------------------------------

  /// Creates a live Competition bet and returns its generated id.
  ///
  /// A competition is several players with one eventual winner. It is written
  /// with its participants in a single transaction so a bet never exists
  /// half-created. The stake is supplied as exactly one of [stakeText] (for a
  /// chore/favor) or [stakeAmountCents] (for money), matching [currency]; the
  /// mismatched shapes are rejected so bad data can't reach the ledger later.
  /// A competition needs at least two participants (a winner and a loser).
  Future<int> createCompetition({
    required String title,
    required WagerCurrency currency,
    String? stakeText,
    int? stakeAmountCents,
    required List<int> participantMemberIds,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'A bet needs a title');
    }
    if (participantMemberIds.length < 2) {
      throw ArgumentError.value(
        participantMemberIds,
        'participantMemberIds',
        'A competition needs at least two participants',
      );
    }
    final trimmedStakeText = stakeText?.trim();
    if (currency == WagerCurrency.money) {
      if (stakeAmountCents == null || stakeAmountCents <= 0) {
        throw ArgumentError.value(
          stakeAmountCents,
          'stakeAmountCents',
          'A money bet needs a positive amount',
        );
      }
    } else {
      if (trimmedStakeText == null || trimmedStakeText.isEmpty) {
        throw ArgumentError.value(
          stakeText,
          'stakeText',
          'A ${currency.name} bet needs a stake description',
        );
      }
    }

    // Normalise so exactly the column matching the currency is populated.
    final isMoney = currency == WagerCurrency.money;
    return transaction(() async {
      final betId = await into(bets).insert(
        BetsCompanion.insert(
          title: trimmedTitle,
          type: BetType.competition,
          currency: currency,
          stakeText: Value(isMoney ? null : trimmedStakeText),
          stakeAmountCents: Value(isMoney ? stakeAmountCents : null),
        ),
      );
      await batch((b) {
        b.insertAll(betParticipants, [
          for (final memberId in participantMemberIds)
            BetParticipantsCompanion.insert(betId: betId, memberId: memberId),
        ]);
      });
      return betId;
    });
  }

  /// Creates a live Proposition bet and returns its generated id.
  ///
  /// A proposition is people taking sides on a yes/no-style outcome. Instead of
  /// individual entrants, every participant is assigned to one of two labelled
  /// sides ([sideALabel]/[sideBLabel], e.g. "Yes"/"No"). It is written with its
  /// participants in a single transaction so a bet never exists half-created.
  /// The stake follows the same [stakeText]/[stakeAmountCents] contract as
  /// [createCompetition]. Each side needs at least one participant, and a
  /// member may only be on one side.
  Future<int> createProposition({
    required String title,
    required WagerCurrency currency,
    String? stakeText,
    int? stakeAmountCents,
    required String sideALabel,
    required String sideBLabel,
    required List<int> sideAMemberIds,
    required List<int> sideBMemberIds,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'A bet needs a title');
    }
    final trimmedSideALabel = sideALabel.trim();
    final trimmedSideBLabel = sideBLabel.trim();
    if (trimmedSideALabel.isEmpty || trimmedSideBLabel.isEmpty) {
      throw ArgumentError.value(
        sideALabel,
        'sideALabel',
        'Both sides need a label',
      );
    }
    if (sideAMemberIds.isEmpty || sideBMemberIds.isEmpty) {
      throw ArgumentError.value(
        sideAMemberIds,
        'sideAMemberIds',
        'A proposition needs at least one participant on each side',
      );
    }
    if (sideAMemberIds.toSet().intersection(sideBMemberIds.toSet()).isNotEmpty) {
      throw ArgumentError.value(
        sideBMemberIds,
        'sideBMemberIds',
        'A member cannot be on both sides of a proposition',
      );
    }
    final trimmedStakeText = stakeText?.trim();
    if (currency == WagerCurrency.money) {
      if (stakeAmountCents == null || stakeAmountCents <= 0) {
        throw ArgumentError.value(
          stakeAmountCents,
          'stakeAmountCents',
          'A money bet needs a positive amount',
        );
      }
    } else {
      if (trimmedStakeText == null || trimmedStakeText.isEmpty) {
        throw ArgumentError.value(
          stakeText,
          'stakeText',
          'A ${currency.name} bet needs a stake description',
        );
      }
    }

    final isMoney = currency == WagerCurrency.money;
    return transaction(() async {
      final betId = await into(bets).insert(
        BetsCompanion.insert(
          title: trimmedTitle,
          type: BetType.proposition,
          currency: currency,
          stakeText: Value(isMoney ? null : trimmedStakeText),
          stakeAmountCents: Value(isMoney ? stakeAmountCents : null),
          sideALabel: Value(trimmedSideALabel),
          sideBLabel: Value(trimmedSideBLabel),
        ),
      );
      await batch((b) {
        b.insertAll(betParticipants, [
          for (final memberId in sideAMemberIds)
            BetParticipantsCompanion.insert(
              betId: betId,
              memberId: memberId,
              side: Value(PropositionSide.sideA.name),
            ),
          for (final memberId in sideBMemberIds)
            BetParticipantsCompanion.insert(
              betId: betId,
              memberId: memberId,
              side: Value(PropositionSide.sideB.name),
            ),
        ]);
      });
      return betId;
    });
  }

  /// A live stream of open (unresolved) bets, newest first, each paired with
  /// its participating members. Riverpod turns this into a reactive Bets list.
  Stream<List<BetWithParticipants>> watchOpenBets() {
    return _openBetsQuery().watch().map(_groupBets);
  }

  /// One-shot read of the open bets with participants. Mirrors [watchOpenBets]
  /// for tests and snapshot reads.
  Future<List<BetWithParticipants>> getOpenBets() {
    return _openBetsQuery().get().then(_groupBets);
  }

  /// The join backing the open-bets reads: every open bet left-joined to its
  /// participants and their member rows, newest bet first.
  JoinedSelectStatement<HasResultSet, dynamic> _openBetsQuery() {
    return (select(bets)
          ..where((b) => b.status.equalsValue(BetStatus.open))
          // Newest first. Ordered by the autoincrement id rather than
          // createdAt, whose one-second resolution can't separate bets created
          // in the same instant; id is a monotonic, tie-free insertion order.
          ..orderBy([
            (b) => OrderingTerm(expression: b.id, mode: OrderingMode.desc),
          ]))
        .join([
      leftOuterJoin(
        betParticipants,
        betParticipants.betId.equalsExp(bets.id),
      ),
      leftOuterJoin(
        members,
        members.id.equalsExp(betParticipants.memberId),
      ),
    ]);
  }

  /// Folds the flat join rows into one [BetWithParticipants] per bet. Relies on
  /// the query's ordering: bet order is preserved by first appearance, and a
  /// [LinkedHashMap] keeps that insertion order.
  List<BetWithParticipants> _groupBets(List<TypedResult> rows) {
    final grouped = <int, BetWithParticipants>{};
    for (final row in rows) {
      final bet = row.readTable(bets);
      final entry = grouped.putIfAbsent(
        bet.id,
        () => BetWithParticipants(bet: bet, participants: [], sides: {}),
      );
      final member = row.readTableOrNull(members);
      if (member != null) {
        entry.participants.add(member);
        final side = propositionSideFromDb(
          row.readTableOrNull(betParticipants)?.side,
        );
        if (side != null) {
          entry.sides[member.id] = side;
        }
      }
    }
    return grouped.values.toList();
  }

  /// Resolves an open Competition by naming [winnerMemberId] the winner.
  ///
  /// In one transaction: every other participant is a loser who now owes the
  /// bet's stake to the winner (one [Debts] row each), the winner's win count
  /// and each loser's loss count go up by one, and the bet flips to
  /// [BetStatus.resolved] — dropping it out of [watchOpenBets].
  Future<void> resolveCompetition({
    required int betId,
    required int winnerMemberId,
  }) {
    return transaction(() async {
      final bet = await (select(
        bets,
      )..where((b) => b.id.equals(betId))).getSingleOrNull();
      if (bet == null) {
        throw ArgumentError.value(betId, 'betId', 'No such bet');
      }
      if (bet.type != BetType.competition) {
        throw ArgumentError.value(
          betId,
          'betId',
          'Only a Competition can be resolved with a single winner',
        );
      }
      if (bet.status != BetStatus.open) {
        throw StateError('Bet $betId is not open');
      }

      final participantRows = await (select(
        betParticipants,
      )..where((p) => p.betId.equals(betId))).get();
      final participantIds = participantRows.map((p) => p.memberId).toList();
      if (!participantIds.contains(winnerMemberId)) {
        throw ArgumentError.value(
          winnerMemberId,
          'winnerMemberId',
          'The winner must be a participant in this bet',
        );
      }

      final loserIds = participantIds.where((id) => id != winnerMemberId);

      await batch((b) {
        b.insertAll(debts, [
          for (final loserId in loserIds)
            DebtsCompanion.insert(
              betId: betId,
              fromMemberId: Value(loserId),
              toMemberId: Value(winnerMemberId),
              currency: bet.currency,
              stakeText: Value(bet.stakeText),
              stakeAmountCents: Value(bet.stakeAmountCents),
            ),
        ]);
      });

      for (final loserId in loserIds) {
        await _incrementLosses(loserId);
      }
      await _incrementWins(winnerMemberId);

      await (update(bets)..where((b) => b.id.equals(betId))).write(
        const BetsCompanion(status: Value(BetStatus.resolved)),
      );
    });
  }

  /// Resolves an open Proposition by declaring [winningSide] the winner.
  ///
  /// In one transaction: exactly one [Debts] row is written at the side level
  /// — the losing side owes the bet's stake to the winning side, named by
  /// their labels rather than any individual member — every member of the
  /// winning side gets a win, every member of the losing side gets a loss, and
  /// the bet flips to [BetStatus.resolved] — dropping it out of
  /// [watchOpenBets].
  Future<void> resolveProposition({
    required int betId,
    required PropositionSide winningSide,
  }) {
    return transaction(() async {
      final bet = await (select(
        bets,
      )..where((b) => b.id.equals(betId))).getSingleOrNull();
      if (bet == null) {
        throw ArgumentError.value(betId, 'betId', 'No such bet');
      }
      if (bet.type != BetType.proposition) {
        throw ArgumentError.value(
          betId,
          'betId',
          'Only a Proposition can be resolved with a winning side',
        );
      }
      if (bet.status != BetStatus.open) {
        throw StateError('Bet $betId is not open');
      }

      final participantRows = await (select(
        betParticipants,
      )..where((p) => p.betId.equals(betId))).get();
      final winnerIds = [
        for (final p in participantRows)
          if (propositionSideFromDb(p.side) == winningSide) p.memberId,
      ];
      final loserIds = [
        for (final p in participantRows)
          if (propositionSideFromDb(p.side) != winningSide) p.memberId,
      ];
      if (winnerIds.isEmpty || loserIds.isEmpty) {
        throw StateError(
          'Bet $betId needs participants on both sides to resolve',
        );
      }

      final winningLabel = winningSide == PropositionSide.sideA
          ? bet.sideALabel!
          : bet.sideBLabel!;
      final losingLabel = winningSide == PropositionSide.sideA
          ? bet.sideBLabel!
          : bet.sideALabel!;

      await into(debts).insert(
        DebtsCompanion.insert(
          betId: betId,
          fromSideLabel: Value(losingLabel),
          toSideLabel: Value(winningLabel),
          currency: bet.currency,
          stakeText: Value(bet.stakeText),
          stakeAmountCents: Value(bet.stakeAmountCents),
        ),
      );

      for (final winnerId in winnerIds) {
        await _incrementWins(winnerId);
      }
      for (final loserId in loserIds) {
        await _incrementLosses(loserId);
      }

      await (update(bets)..where((b) => b.id.equals(betId))).write(
        const BetsCompanion(status: Value(BetStatus.resolved)),
      );
    });
  }

  Future<void> _incrementWins(int memberId) async {
    final member = await (select(
      members,
    )..where((m) => m.id.equals(memberId))).getSingle();
    await (update(members)..where((m) => m.id.equals(memberId))).write(
      MembersCompanion(wins: Value(member.wins + 1)),
    );
  }

  Future<void> _incrementLosses(int memberId) async {
    final member = await (select(
      members,
    )..where((m) => m.id.equals(memberId))).getSingle();
    await (update(members)..where((m) => m.id.equals(memberId))).write(
      MembersCompanion(losses: Value(member.losses + 1)),
    );
  }

  // --- Ledger -----------------------------------------------------------

  /// A live stream of every outstanding debt, newest first, each paired with
  /// its from/to members (null for a side-level Proposition debt). Slice 4
  /// keeps this flat (no netting) — netting arrives in a later slice.
  Stream<List<DebtWithMembers>> watchOutstandingDebts() {
    return _debtsQuery().watch().map(_mapDebtRows);
  }

  /// One-shot read of the outstanding debts. Mirrors [watchOutstandingDebts].
  Future<List<DebtWithMembers>> getOutstandingDebts() {
    return _debtsQuery().get().then(_mapDebtRows);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _debtsQuery() {
    final toMembers = alias(members, 'to_members');
    return (select(debts)..orderBy([
          (d) => OrderingTerm(expression: d.id, mode: OrderingMode.desc),
        ]))
        .join([
      // Left outer: a side-level Proposition debt has no member on either
      // end, only a side label.
      leftOuterJoin(members, members.id.equalsExp(debts.fromMemberId)),
      leftOuterJoin(toMembers, toMembers.id.equalsExp(debts.toMemberId)),
    ]);
  }

  List<DebtWithMembers> _mapDebtRows(List<TypedResult> rows) {
    final toMembers = alias(members, 'to_members');
    return [
      for (final row in rows)
        DebtWithMembers(
          debt: row.readTable(debts),
          fromMember: row.readTableOrNull(members),
          toMember: row.readTableOrNull(toMembers),
        ),
    ];
  }

  // --- Standings ----------------------------------------------------------

  /// A live stream of every member's all-time win–loss record, ordered by
  /// wins descending.
  Stream<List<Member>> watchStandings() {
    return (select(members)
          ..orderBy([
            (m) => OrderingTerm(expression: m.wins, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// One-shot read of the standings. Mirrors [watchStandings].
  Future<List<Member>> getStandings() {
    return (select(members)
          ..orderBy([
            (m) => OrderingTerm(expression: m.wins, mode: OrderingMode.desc),
          ]))
        .get();
  }
}
