import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/widgets/empty_state.dart';
import 'member_editor_sheet.dart';
import 'member_identifier.dart';
import 'roster_providers.dart';

/// The roster management screen: the household's people, and the place to add,
/// rename, and remove them. Reached from the Roster tab in the nav shell.
///
/// Reads are reactive (it watches [rosterProvider]); writes go through
/// [rosterRepositoryProvider]. Any change reflects immediately across the app.
class RosterScreen extends ConsumerWidget {
  const RosterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roster = ref.watch(rosterProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Roster')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addMember(context, ref),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add member'),
      ),
      body: roster.when(
        data: (members) => members.isEmpty
            ? const EmptyState(
                icon: Icons.groups_outlined,
                title: 'No one here yet',
                message: 'Add the people you live with to start keeping score.',
              )
            : _RosterList(members: members),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Could not load roster: $error')),
      ),
    );
  }

  Future<void> _addMember(BuildContext context, WidgetRef ref) async {
    final draft = await showMemberEditor(context);
    if (draft == null) return;
    await ref
        .read(rosterRepositoryProvider)
        .add(name: draft.name, identifier: draft.identifier);
  }
}

/// The scrollable list of members. Tapping a row edits it; the overflow menu
/// offers edit and remove.
class _RosterList extends ConsumerWidget {
  const _RosterList({required this.members});

  final List<Member> members;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      // Extra bottom padding so the FAB never covers the last row.
      padding: const EdgeInsets.only(top: 8, bottom: 96),
      itemCount: members.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        final member = members[index];
        return ListTile(
          leading: MemberAvatar(
            identifier: member.identifier,
            name: member.name,
          ),
          title: Text(member.name),
          trailing: PopupMenuButton<_MemberAction>(
            onSelected: (action) => switch (action) {
              _MemberAction.edit => _editMember(context, ref, member),
              _MemberAction.remove => _removeMember(context, ref, member),
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _MemberAction.edit,
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Edit'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: _MemberAction.remove,
                child: ListTile(
                  leading: Icon(Icons.person_remove_outlined),
                  title: Text('Remove'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          onTap: () => _editMember(context, ref, member),
        );
      },
    );
  }

  Future<void> _editMember(
    BuildContext context,
    WidgetRef ref,
    Member member,
  ) async {
    final draft = await showMemberEditor(
      context,
      initialName: member.name,
      initialIdentifier: member.identifier,
    );
    if (draft == null) return;
    // Name and identifier are edited together in the sheet; one write persists
    // both.
    await ref.read(rosterRepositoryProvider).update(
          member.id,
          name: draft.name,
          identifier: draft.identifier,
        );
  }

  Future<void> _removeMember(
    BuildContext context,
    WidgetRef ref,
    Member member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${member.name}?'),
        content: const Text(
          "They'll be taken off the roster. This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(rosterRepositoryProvider).remove(member.id);
  }
}

enum _MemberAction { edit, remove }
