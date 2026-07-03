import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tally/core/database/database.dart';

/// Data-layer tests for the household roster (Slice 2). Follows the harness set
/// in `test/core/database/database_test.dart`: a real [AppDatabase] driven
/// against an in-memory Drift executor, asserting on observable query results
/// — create, list, rename, and remove — not on implementation details.
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Roster create', () {
    test('adds a member with a name and identifier', () async {
      final id = await db.addMember(name: 'Alex', identifier: '#5B4BF0');
      final members = await db.getMembers();
      expect(members, hasLength(1));
      expect(members.single.id, id);
      expect(members.single.name, 'Alex');
      expect(members.single.identifier, '#5B4BF0');
    });

    test('trims surrounding whitespace from the name', () async {
      await db.addMember(name: '  Sam  ', identifier: '🎲');
      final members = await db.getMembers();
      expect(members.single.name, 'Sam');
    });

    test('accepts an emoji identifier as well as a colour', () async {
      await db.addMember(name: 'Robin', identifier: '🦊');
      final members = await db.getMembers();
      expect(members.single.identifier, '🦊');
    });
  });

  group('Roster list', () {
    test('returns members in insertion order', () async {
      await db.addMember(name: 'Alex', identifier: '#EF5350');
      await db.addMember(name: 'Sam', identifier: '#42A5F5');
      await db.addMember(name: 'Robin', identifier: '#66BB6A');
      final names = (await db.getMembers()).map((m) => m.name).toList();
      expect(names, ['Alex', 'Sam', 'Robin']);
    });

    test('imposes no cap on roster size', () async {
      for (var i = 0; i < 50; i++) {
        await db.addMember(name: 'Member $i', identifier: '#5B4BF0');
      }
      expect(await db.getMembers(), hasLength(50));
    });

    test('watchMembers reflects the current roster and tracks changes', () async {
      await db.addMember(name: 'Alex', identifier: '#5B4BF0');
      final first = await db.watchMembers().first;
      expect(first.map((m) => m.name), ['Alex']);

      await db.addMember(name: 'Sam', identifier: '#42A5F5');
      final next = await db.watchMembers().first;
      expect(next.map((m) => m.name), ['Alex', 'Sam']);
    });
  });

  group('Roster rename / update', () {
    test('renames a member, leaving the identifier untouched', () async {
      final id = await db.addMember(name: 'Alex', identifier: '#5B4BF0');
      final changed = await db.updateMember(id, name: 'Alexander');
      expect(changed, 1);
      final member = (await db.getMembers()).single;
      expect(member.name, 'Alexander');
      expect(member.identifier, '#5B4BF0');
    });

    test('updates name and identifier together in one call', () async {
      final id = await db.addMember(name: 'Sam', identifier: '#42A5F5');
      await db.updateMember(id, name: 'Samantha', identifier: '🏆');
      final member = (await db.getMembers()).single;
      expect(member.name, 'Samantha');
      expect(member.identifier, '🏆');
    });

    test('changes only the identifier when no name is given', () async {
      final id = await db.addMember(name: 'Robin', identifier: '#66BB6A');
      await db.updateMember(id, identifier: '🦊');
      final member = (await db.getMembers()).single;
      expect(member.name, 'Robin');
      expect(member.identifier, '🦊');
    });

    test('changes nothing for an unknown id', () async {
      await db.addMember(name: 'Alex', identifier: '#5B4BF0');
      final changed = await db.updateMember(999, name: 'Ghost');
      expect(changed, 0);
      expect((await db.getMembers()).single.name, 'Alex');
    });
  });

  group('Roster remove', () {
    test('removes the named member and leaves the rest', () async {
      final alex = await db.addMember(name: 'Alex', identifier: '#EF5350');
      await db.addMember(name: 'Sam', identifier: '#42A5F5');
      final removed = await db.removeMember(alex);
      expect(removed, 1);
      final names = (await db.getMembers()).map((m) => m.name).toList();
      expect(names, ['Sam']);
    });

    test('removing an unknown id is a no-op', () async {
      await db.addMember(name: 'Alex', identifier: '#5B4BF0');
      final removed = await db.removeMember(999);
      expect(removed, 0);
      expect(await db.getMembers(), hasLength(1));
    });
  });
}
