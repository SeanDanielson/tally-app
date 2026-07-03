import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/widgets/empty_state.dart';
import '../bets/bet_formatting.dart';
import '../roster/member_identifier.dart';
import 'ledger_providers.dart';

/// The Ledger tab: money debts between any two people net into a single
/// directional balance, shown alongside chore/favor debts, which stay
/// discrete line items — they are never netted.
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(ledgerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ledger')),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Could not load the ledger: $error')),
        data: (ledger) => ledger.isEmpty
            ? const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Nothing owed',
                message: 'Resolve a bet and who-owes-what shows up here.',
              )
            : _LedgerList(entries: ledger),
      ),
    );
  }
}

class _LedgerList extends StatelessWidget {
  const _LedgerList({required this.entries});

  final LedgerEntries entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (entries.moneyBalances.isNotEmpty) ...[
          _SectionHeader(title: 'Money', theme: theme),
          const SizedBox(height: 8),
          for (final balance in entries.moneyBalances) ...[
            _NetMoneyBalanceCard(balance: balance),
            const SizedBox(height: 8),
          ],
        ],
        if (entries.nonMoneyDebts.isNotEmpty) ...[
          if (entries.moneyBalances.isNotEmpty) const SizedBox(height: 8),
          _SectionHeader(title: 'Chores & Favors', theme: theme),
          const SizedBox(height: 8),
          for (final debt in entries.nonMoneyDebts) ...[
            _DebtCard(entry: debt),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.theme});

  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// A card for a single netted money balance between two members: one
/// directional amount, already collapsed from every money debt between them.
class _NetMoneyBalanceCard extends StatelessWidget {
  const _NetMoneyBalanceCard({required this.balance});

  final NetMoneyBalance balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            MemberAvatar(
              identifier: balance.fromMember.identifier,
              name: balance.fromMember.name,
              radius: 16,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${balance.fromMember.name} owes ${balance.toMember.name}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    BetFormatting.formatCents(balance.amountCents),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            MemberAvatar(
              identifier: balance.toMember.identifier,
              name: balance.toMember.name,
              radius: 16,
            ),
          ],
        ),
      ),
    );
  }
}

/// A card for a single discrete, non-money (chore/favor) debt.
class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.entry});

  final DebtWithMembers entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final debt = entry.debt;
    final stake = debt.stakeText ?? '';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            MemberAvatar(
              identifier: entry.fromMember.identifier,
              name: entry.fromMember.name,
              radius: 16,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.fromMember.name} owes ${entry.toMember.name}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    stake,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            MemberAvatar(
              identifier: entry.toMember.identifier,
              name: entry.toMember.name,
              radius: 16,
            ),
          ],
        ),
      ),
    );
  }
}
