import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/widgets/empty_state.dart';
import '../../routing/app_router.dart';
import '../roster/member_identifier.dart';
import 'bet_formatting.dart';
import 'bets_providers.dart';

/// The Bets tab: every open (unresolved) bet, newest first, with a button to
/// post a new one and a way to resolve it — Competition and Proposition each
/// with their own tailored create and resolve flow.
class BetsScreen extends ConsumerWidget {
  const BetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final openBets = ref.watch(openBetsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewBetSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New bet'),
      ),
      body: openBets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Could not load bets: $error')),
        data: (bets) => bets.isEmpty
            ? const EmptyState(
                icon: Icons.casino_outlined,
                title: 'No bets yet',
                message: 'Post a bet and it will show up here.',
              )
            : _OpenBetsList(bets: bets),
      ),
    );
  }

  /// Lets the member choose which tailored create flow to open: Competition
  /// (several players, one winner) or Proposition (people take sides).
  Future<void> _showNewBetSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: const Text('Competition'),
              subtitle: const Text('Several players, one winner'),
              onTap: () {
                Navigator.of(context).pop();
                context.push(Routes.newCompetition);
              },
            ),
            ListTile(
              leading: const Icon(Icons.balance_outlined),
              title: const Text('Proposition'),
              subtitle: const Text('People take sides on an outcome'),
              onTap: () {
                Navigator.of(context).pop();
                context.push(Routes.newProposition);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// The scrollable list of open bets.
class _OpenBetsList extends StatelessWidget {
  const _OpenBetsList({required this.bets});

  final List<BetWithParticipants> bets;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      // Extra bottom padding so the FAB never covers the last card.
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      itemCount: bets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _BetCard(entry: bets[index]),
    );
  }
}

/// A single open bet: its title, the stake (with a currency chip), the
/// participants, and — for a Competition — a button to resolve it.
class _BetCard extends ConsumerWidget {
  const _BetCard({required this.entry});

  final BetWithParticipants entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bet = entry.bet;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(bet.title, style: theme.textTheme.titleMedium),
                ),
                _CurrencyChip(currency: bet.currency),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              BetFormatting.stakeSummary(bet),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (bet.type == BetType.proposition)
              _SidesParticipants(entry: entry)
            else
              _ParticipantAvatars(participants: entry.participants),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: () => _showResolveSheet(context, ref),
                child: const Text('Resolve'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showResolveSheet(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) => entry.bet.type == BetType.competition
          ? _ResolveCompetitionSheet(entry: entry)
          : _ResolvePropositionSheet(entry: entry),
    );
  }
}

/// A Proposition's participants, grouped into their two labelled sides.
class _SidesParticipants extends StatelessWidget {
  const _SidesParticipants({required this.entry});

  final BetWithParticipants entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bet = entry.bet;
    final sideA = [
      for (final member in entry.participants)
        if (entry.sides[member.id] == PropositionSide.sideA) member,
    ];
    final sideB = [
      for (final member in entry.participants)
        if (entry.sides[member.id] == PropositionSide.sideB) member,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          bet.sideALabel ?? 'Side A',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        _ParticipantAvatars(participants: sideA),
        const SizedBox(height: 10),
        Text(
          bet.sideBLabel ?? 'Side B',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        _ParticipantAvatars(participants: sideB),
      ],
    );
  }
}

/// A bottom sheet that picks the single winner of a Competition and resolves
/// it. Every other participant becomes a loser who owes the stake to the
/// winner.
class _ResolveCompetitionSheet extends ConsumerWidget {
  const _ResolveCompetitionSheet({required this.entry});

  final BetWithParticipants entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Who won "${entry.bet.title}"?',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final member in entry.participants)
              ListTile(
                leading: MemberAvatar(
                  identifier: member.identifier,
                  name: member.name,
                  radius: 16,
                ),
                title: Text(member.name),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  await ref
                      .read(betsRepositoryProvider)
                      .resolveCompetition(
                        betId: entry.bet.id,
                        winnerMemberId: member.id,
                      );
                  navigator.pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// A bottom sheet that declares the winning side of a Proposition and
/// resolves it. The debt is recorded once at the side level — the losing side
/// owes the winning side — and every member of the losing side gets a loss
/// while every member of the winning side gets a win.
class _ResolvePropositionSheet extends ConsumerWidget {
  const _ResolvePropositionSheet({required this.entry});

  final BetWithParticipants entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bet = entry.bet;
    final sideAMembers = [
      for (final member in entry.participants)
        if (entry.sides[member.id] == PropositionSide.sideA) member,
    ];
    final sideBMembers = [
      for (final member in entry.participants)
        if (entry.sides[member.id] == PropositionSide.sideB) member,
    ];

    Future<void> resolve(PropositionSide winningSide) async {
      final navigator = Navigator.of(context);
      await ref
          .read(betsRepositoryProvider)
          .resolveProposition(betId: bet.id, winningSide: winningSide);
      navigator.pop();
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Which side won "${bet.title}"?',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ListTile(
              title: Text(bet.sideALabel ?? 'Side A'),
              subtitle: Text(sideAMembers.map((m) => m.name).join(', ')),
              onTap: () => resolve(PropositionSide.sideA),
            ),
            ListTile(
              title: Text(bet.sideBLabel ?? 'Side B'),
              subtitle: Text(sideBMembers.map((m) => m.name).join(', ')),
              onTap: () => resolve(PropositionSide.sideB),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small pill naming the wager currency.
class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({required this.currency});

  final WagerCurrency currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        BetFormatting.currencyLabel(currency),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

/// A compact row of participant avatars with their names, wrapping as needed.
class _ParticipantAvatars extends StatelessWidget {
  const _ParticipantAvatars({required this.participants});

  final List<Member> participants;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final member in participants)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MemberAvatar(
                identifier: member.identifier,
                name: member.name,
                radius: 12,
              ),
              const SizedBox(width: 6),
              Text(member.name, style: theme.textTheme.bodySmall),
            ],
          ),
      ],
    );
  }
}
