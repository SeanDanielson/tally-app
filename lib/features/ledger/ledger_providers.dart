import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers/app_providers.dart';

/// The live list of outstanding debts, streamed straight from Drift. The
/// Ledger tab watches this, so a newly resolved bet's debts show up
/// immediately.
final ledgerProvider = StreamProvider<List<DebtWithMembers>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchOutstandingDebts();
});
