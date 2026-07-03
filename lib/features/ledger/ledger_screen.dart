import 'package:flutter/material.dart';

import '../../core/widgets/empty_state.dart';

/// The Ledger tab. Populated once bets can be resolved into debts.
class LedgerScreen extends StatelessWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ledger')),
      body: const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Nothing owed',
        message: 'Resolve a bet and who-owes-what shows up here.',
      ),
    );
  }
}
