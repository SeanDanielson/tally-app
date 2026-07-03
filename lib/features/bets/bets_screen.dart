import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/win_celebration.dart';
import '../../routing/app_router.dart';
import '../roster/member_identifier.dart';
import 'bet_formatting.dart';
import 'bets_providers.dart';

/// The Bets tab: every open (unresolved) bet, newest first, with a button to
/// post a new one and, for a Competition, a way to resolve it.
class BetsScreen extends ConsumerWidget {
  const BetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final openBets = ref.watch(openBetsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.newCompetition),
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
            _ParticipantAvatars(participants: entry.participants),
            if (bet.type == BetType.competition) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  onPressed: () => _showResolveSheet(context, ref),
                  child: const Text('Resolve'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showResolveSheet(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) => _ResolveCompetitionSheet(entry: entry),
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
                  final overlayState = Overlay.of(context, rootOverlay: true);
                  final reduceMotion = MediaQuery.of(context).disableAnimations;
                  await ref
                      .read(betsRepositoryProvider)
                      .resolveCompetition(
                        betId: entry.bet.id,
                        winnerMemberId: member.id,
                      );
                  navigator.pop();
                  showWinCelebration(
                    overlayState,
                    winnerName: member.name,
                    reduceMotion: reduceMotion,
                  );
                },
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
