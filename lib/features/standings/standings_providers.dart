import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers/app_providers.dart';

/// The live all-time win–loss standings, ordered by wins descending, streamed
/// straight from Drift.
final standingsProvider = StreamProvider<List<Member>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchStandings();
});
