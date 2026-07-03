import 'package:drift/drift.dart';

part 'database.g.dart';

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
}

/// The on-device Drift database.
///
/// The [QueryExecutor] is injected so the app can hand in a real on-device
/// connection while tests hand in an ephemeral in-memory one. This is the
/// single seam every future data-layer test drives against.
@DriftDatabase(tables: [AppMeta, Members])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(members);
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
}
