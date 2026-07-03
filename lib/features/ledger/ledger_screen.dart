import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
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
    final stake = debt.currency == WagerCurrency.money
        ? BetFormatting.formatCents(debt.stakeAmountCents ?? 0)
        : debt.stakeText ?? '';
    // A Competition debt names members on both ends; a Proposition debt is
    // recorded once at the side level, so it names sides instead.
    final fromName = entry.fromMember?.name ??
        BetFormatting.sideLabel(debt.fromSideLabel ?? '');
    final toName =
        entry.toMember?.name ?? BetFormatting.sideLabel(debt.toSideLabel ?? '');
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _DebtPartyBadge(member: entry.fromMember),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$fromName owes $toName',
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
            _DebtPartyBadge(member: entry.toMember),
          ],
        ),
      ),
    );
  }
}

/// The avatar for one end of a debt: a member's avatar for a Competition
/// debt, or a generic "side" icon for a Proposition's side-level debt.
class _DebtPartyBadge extends StatelessWidget {
  const _DebtPartyBadge({required this.member});

  final Member? member;

  @override
  Widget build(BuildContext context) {
    final member = this.member;
    if (member != null) {
      return MemberAvatar(
        identifier: member.identifier,
        name: member.name,
        radius: 16,
      );
    }
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: 16,
      backgroundColor: theme.colorScheme.secondaryContainer,
      child: Icon(
        Icons.groups_outlined,
        size: 18,
        color: theme.colorScheme.onSecondaryContainer,
      ),
    );
  }
}
