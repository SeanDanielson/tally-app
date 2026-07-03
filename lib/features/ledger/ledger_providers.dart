import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers/app_providers.dart';

/// The live list of outstanding (unsettled) debts, streamed straight from
/// Drift. The Ledger tab watches this, so a newly resolved bet's debts show
/// up immediately, and a settled debt disappears immediately.
final ledgerProvider = StreamProvider<List<DebtWithMembers>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchOutstandingDebts();
});

/// The live list of settled debts — the history log. The History screen
/// watches this.
final ledgerHistoryProvider = StreamProvider<List<DebtWithMembers>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchSettledDebts();
});

/// Thin write-side facade over the database for settling debts, mirroring the
/// roster/bets repositories. The UI never touches [AppDatabase] directly;
/// reads flow through [ledgerProvider]/[ledgerHistoryProvider], this is only
/// the command side.
final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  return LedgerRepository(ref.watch(appDatabaseProvider));
});

/// Write operations on the ledger.
class LedgerRepository {
  LedgerRepository(this._database);

  final AppDatabase _database;

  /// Marks a single discrete (chore/favor) debt settled. See
  /// [AppDatabase.settleDebt].
  Future<int> settleDebt(int debtId) {
    return _database.settleDebt(debtId);
  }

  /// Settles the whole netted money balance between two members in one
  /// action. See [AppDatabase.settleMoneyBetween].
  Future<int> settleMoneyBetween({
    required int memberAId,
    required int memberBId,
  }) {
    return _database.settleMoneyBetween(
      memberAId: memberAId,
      memberBId: memberBId,
    );
  }
}
