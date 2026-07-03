import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers/app_providers.dart';

/// The Ledger tab's live picture, streamed straight from Drift: money debts
/// netted per pair of members, plus every chore/favor debt as a discrete
/// line item. A newly resolved bet's debts show up immediately.
final ledgerProvider = StreamProvider<LedgerEntries>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchLedgerEntries();
});
