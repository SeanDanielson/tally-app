import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/widgets/empty_state.dart';
import '../bets/bet_formatting.dart';
import '../roster/member_identifier.dart';
import 'ledger_providers.dart';

/// The settled-history log: every debt that has been squared away, most
/// recently settled first. Settling never deletes a debt — this is a
/// permanent record of what used to be owed.
class LedgerHistoryScreen extends ConsumerWidget {
  const LedgerHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settled = ref.watch(ledgerHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settled history')),
      body: settled.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Could not load history: $error')),
        data: (entries) => entries.isEmpty
            ? const EmptyState(
                icon: Icons.history,
                title: 'Nothing settled yet',
                message: 'Debts you settle from the Ledger show up here.',
              )
            : _SettledList(entries: entries),
      ),
    );
  }
}

class _SettledList extends StatelessWidget {
  const _SettledList({required this.entries});

  final List<DebtWithMembers> entries;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _SettledCard(entry: entries[index]),
    );
  }
}

class _SettledCard extends StatelessWidget {
  const _SettledCard({required this.entry});

  final DebtWithMembers entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final debt = entry.debt;
    final stake = debt.currency == WagerCurrency.money
        ? BetFormatting.formatCents(debt.stakeAmountCents ?? 0)
        : debt.stakeText ?? '';
    final settledAt = debt.settledAt;
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHighest,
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
                    '${entry.fromMember.name} owed ${entry.toMember.name}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    stake,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (settledAt != null)
                    Text(
                      'Settled ${_formatDate(settledAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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
            const SizedBox(width: 4),
            Icon(Icons.check_circle, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
