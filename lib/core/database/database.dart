import 'package:drift/drift.dart';

part 'database.g.dart';

/// A minimal key/value store.
///
/// In the walking skeleton this exists only to prove the full persistence
/// thread end to end (write a value, read it back, survive an app restart).
/// Feature tables (members, bets, debts, …) arrive in later slices.
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The on-device Drift database.
///
/// The [QueryExecutor] is injected so the app can hand in a real on-device
/// connection while tests hand in an ephemeral in-memory one. This is the
/// single seam every future data-layer test drives against.
@DriftDatabase(tables: [AppMeta])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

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
}
