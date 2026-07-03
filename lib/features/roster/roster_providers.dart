import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers/app_providers.dart';

/// The live roster, streamed straight from Drift. The screen watches this, so
/// any add/rename/remove reflects immediately without manual refreshes.
final rosterProvider = StreamProvider<List<Member>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchMembers();
});

/// Thin write-side facade over the database for roster mutations. Keeping the
/// mutations behind a provider means the UI never touches [AppDatabase]
/// directly and the seam stays easy to test and evolve.
final rosterRepositoryProvider = Provider<RosterRepository>((ref) {
  return RosterRepository(ref.watch(appDatabaseProvider));
});

/// Write operations on the roster. Reads flow through [rosterProvider]'s
/// stream; this is only the command side.
class RosterRepository {
  RosterRepository(this._database);

  final AppDatabase _database;

  Future<void> add({required String name, required String identifier}) =>
      _database.addMember(name: name, identifier: identifier);

  /// Updates a member's [name] and/or [identifier] in a single write.
  Future<void> update(int id, {String? name, String? identifier}) =>
      _database.updateMember(id, name: name, identifier: identifier);

  Future<void> remove(int id) => _database.removeMember(id);
}
