import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/widgets/count_up_text.dart';
import '../../core/widgets/empty_state.dart';
import '../bets/bet_formatting.dart';
import '../roster/member_identifier.dart';
import 'ledger_providers.dart';

/// The Ledger tab: every outstanding debt, newest first. Netting and settling
/// arrive in later slices — for now each debt is its own flat line item.
class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debts = ref.watch(ledgerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ledger')),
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

class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.entry});

  final DebtWithMembers entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final debt = entry.debt;
    final isMoney = debt.currency == WagerCurrency.money;
    final stakeStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.bold,
    );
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
                  if (isMoney)
                    CountUpText(
                      value: debt.stakeAmountCents ?? 0,
                      format: BetFormatting.formatCents,
                      style: stakeStyle,
                    )
                  else
                    Text(debt.stakeText ?? '', style: stakeStyle),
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
