import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Establishes the data-layer test harness for the whole app: an [AppDatabase]
/// driven against an in-memory Drift executor. Every future slice's data tests
/// follow this pattern — real database, real queries, no self-written mocks.
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppMeta round-trip', () {
    test('returns null for a key that was never set', () async {
      expect(await db.getMeta('last_opened'), isNull);
    });

    test('stores and reads back a value', () async {
      await db.setMeta('last_opened', '2026-07-03T10:00:00.000');
      expect(await db.getMeta('last_opened'), '2026-07-03T10:00:00.000');
    });

    test('overwrites an existing key rather than duplicating it', () async {
      await db.setMeta('last_opened', '2026-07-03T10:00:00.000');
      await db.setMeta('last_opened', '2026-07-04T11:30:00.000');
      expect(await db.getMeta('last_opened'), '2026-07-04T11:30:00.000');
    });

    test('keeps distinct keys independent', () async {
      await db.setMeta('a', '1');
      await db.setMeta('b', '2');
      expect(await db.getMeta('a'), '1');
      expect(await db.getMeta('b'), '2');
    });
  });
}
