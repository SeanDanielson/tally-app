import 'package:flutter/material.dart';

import '../../core/widgets/empty_state.dart';

/// The Standings tab. Populated once bets produce win–loss records.
class StandingsScreen extends StatelessWidget {
  const StandingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Standings')),
      body: const EmptyState(
        icon: Icons.leaderboard_outlined,
        title: 'No standings yet',
        message: 'Win a bet and the leaderboard fills in here.',
      ),
    );
  }
}
