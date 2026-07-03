import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/connection.dart';
import '../database/database.dart';

/// Key used for the walking-skeleton "last opened" persistence probe.
const String lastOpenedKey = 'last_opened';

/// Provides the single app-wide [AppDatabase], backed by the real on-device
/// connection. Tests override this provider with an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(openConnection());
  ref.onDispose(database.close);
  ref.keepAlive();
  return database;
});

/// Reads the timestamp of the *previous* launch (null on first ever launch),
/// then records the current launch time. This is the skeleton's proof that a
/// value written to Drift is read back and survives an app restart.
final lastOpenedProvider = FutureProvider<DateTime?>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final stored = await database.getMeta(lastOpenedKey);
  await database.setMeta(lastOpenedKey, DateTime.now().toIso8601String());
  return stored == null ? null : DateTime.tryParse(stored);
});
