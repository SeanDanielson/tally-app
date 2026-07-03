import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/database.dart';
import '../../core/widgets/empty_state.dart';
import '../../routing/app_router.dart';
import '../bets/bet_formatting.dart';
import '../roster/member_identifier.dart';
import 'ledger_providers.dart';

/// The Ledger tab: every outstanding debt, newest first, with a way to settle
/// it (honor system — no payment integration) and a link to the settled
/// history. Netting arrives in a later slice — for now each debt is its own
/// flat line item.
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debts = ref.watch(ledgerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ledger'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Settled history',
            onPressed: () => context.push(Routes.ledgerHistory),
          ),
        ],
      ),
      body: debts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Could not load the ledger: $error')),
        data: (entries) => entries.isEmpty
            ? const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Nothing owed',
                message: 'Resolve a bet and who-owes-what shows up here.',
              )
            : _DebtsList(entries: entries),
      ),
    );
  }
}

class _DebtsList extends StatelessWidget {
  const _DebtsList({required this.entries});

  final List<DebtWithMembers> entries;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _DebtCard(entry: entries[index]),
    );
  }
}

class _DebtCard extends ConsumerWidget {
  const _DebtCard({required this.entry});

  final DebtWithMembers entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final debt = entry.debt;
    final isMoney = debt.currency == WagerCurrency.money;
    final stake = isMoney
        ? BetFormatting.formatCents(debt.stakeAmountCents ?? 0)
        : debt.stakeText ?? '';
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
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.check_circle_outline),
              tooltip: 'Settle',
              onPressed: () => _confirmSettle(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSettle(BuildContext context, WidgetRef ref) async {
    final isMoney = entry.debt.currency == WagerCurrency.money;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settle up?'),
        content: Text(
          isMoney
              ? 'This clears the whole money balance between '
                    '${entry.fromMember.name} and ${entry.toMember.name} — every '
                    'money debt between them, not just this one. This can\'t be '
                    'partially settled.'
              : 'This marks "${entry.debt.stakeText}" settled and moves it to '
                    'history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Settle'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final repository = ref.read(ledgerRepositoryProvider);
    if (isMoney) {
      await repository.settleMoneyBetween(
        memberAId: entry.fromMember.id,
        memberBId: entry.toMember.id,
      );
    } else {
      await repository.settleDebt(entry.debt.id);
    }
  }
}
