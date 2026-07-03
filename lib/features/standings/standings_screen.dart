import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/widgets/count_up_text.dart';
import '../../core/widgets/empty_state.dart';
import '../roster/member_identifier.dart';
import 'standings_providers.dart';

/// The Standings tab: every member's all-time win–loss record, ordered by
/// wins descending.
class StandingsScreen extends ConsumerWidget {
  const StandingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standings = ref.watch(standingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Standings')),
      body: standings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Could not load standings: $error')),
        data: (members) => members.isEmpty
            ? const EmptyState(
                icon: Icons.leaderboard_outlined,
                title: 'No standings yet',
                message: 'Win a bet and the leaderboard fills in here.',
              )
            : _StandingsList(members: members),
      ),
    );
  }
}

class _StandingsList extends StatelessWidget {
  const _StandingsList({required this.members});

  final List<Member> members;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: members.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _StandingRow(member: members[index]),
    );
  }
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: MemberAvatar(
          identifier: member.identifier,
          name: member.name,
          radius: 18,
        ),
        title: Text(member.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CountUpText(
              value: member.wins,
              format: (n) => '$n',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '–',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            CountUpText(
              value: member.losses,
              format: (n) => '$n',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
