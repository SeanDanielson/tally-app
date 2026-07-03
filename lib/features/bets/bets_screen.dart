import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/empty_state.dart';

/// The Bets tab. Empty in the skeleton — its only job here is to render the
/// empty state and, at the bottom, surface the persisted "last opened" probe
/// so the end-to-end Drift thread is visible in the running app.
class BetsScreen extends ConsumerWidget {
  const BetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastOpened = ref.watch(lastOpenedProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bets')),
      body: Column(
        children: [
          const Expanded(
            child: EmptyState(
              icon: Icons.casino_outlined,
              title: 'No bets yet',
              message: 'Post a bet and it will show up here.',
            ),
          ),
          lastOpened.when(
            data: (value) => _LastOpenedBanner(previousLaunch: value),
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Renders the persisted "last opened" timestamp read back from Drift. On the
/// very first launch there is no prior value, so it welcomes instead.
class _LastOpenedBanner extends StatelessWidget {
  const _LastOpenedBanner({required this.previousLaunch});

  final DateTime? previousLaunch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = previousLaunch == null
        ? 'Welcome to Tally — first launch on this device.'
        : 'Last opened ${_format(previousLaunch!)}';
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  String _format(DateTime dt) {
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
