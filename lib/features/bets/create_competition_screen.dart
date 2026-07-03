import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../roster/member_identifier.dart';
import '../roster/roster_providers.dart';
import 'bet_formatting.dart';
import 'bets_providers.dart';

/// Create flow for a Competition bet: several players, one eventual winner.
///
/// The member gives it a title, picks the wager currency (chore / favor /
/// money), enters the stake (free text, or a dollar amount for money), and
/// selects 2+ participants from the roster. On create the bet is live
/// immediately — there is no accept/join step — and the screen pops back to the
/// Bets list, which updates reactively.
class CreateCompetitionScreen extends ConsumerStatefulWidget {
  const CreateCompetitionScreen({super.key});

  @override
  ConsumerState<CreateCompetitionScreen> createState() =>
      _CreateCompetitionScreenState();
}

class _CreateCompetitionScreenState
    extends ConsumerState<CreateCompetitionScreen> {
  final _titleController = TextEditingController();
  final _stakeController = TextEditingController();
  WagerCurrency _currency = WagerCurrency.chore;
  final _selectedMemberIds = <int>{};
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _stakeController.dispose();
    super.dispose();
  }

  bool get _isMoney => _currency == WagerCurrency.money;

  /// The form is valid when there is a title, a valid stake for the chosen
  /// currency, and at least two participants.
  bool get _canCreate {
    if (_titleController.text.trim().isEmpty) return false;
    if (_selectedMemberIds.length < 2) return false;
    if (_isMoney) {
      return BetFormatting.parseDollarsToCents(_stakeController.text) != null;
    }
    return _stakeController.text.trim().isNotEmpty;
  }

  Future<void> _create() async {
    if (!_canCreate || _saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(betsRepositoryProvider).createCompetition(
            title: _titleController.text,
            currency: _currency,
            stakeText: _isMoney ? null : _stakeController.text,
            stakeAmountCents: _isMoney
                ? BetFormatting.parseDollarsToCents(_stakeController.text)
                : null,
            participantMemberIds: _selectedMemberIds.toList(),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roster = ref.watch(rosterProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('New Competition')),
      body: roster.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Could not load roster: $error')),
        data: (members) => members.length < 2
            ? const _NotEnoughMembers()
            : _buildForm(context, members),
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<Member> members) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            children: [
              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Board game night',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              Text('Wager', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<WagerCurrency>(
                segments: const [
                  ButtonSegment(
                    value: WagerCurrency.chore,
                    label: Text('Chore'),
                    icon: Icon(Icons.cleaning_services_outlined),
                  ),
                  ButtonSegment(
                    value: WagerCurrency.favor,
                    label: Text('Favor'),
                    icon: Icon(Icons.volunteer_activism_outlined),
                  ),
                  ButtonSegment(
                    value: WagerCurrency.money,
                    label: Text('Money'),
                    icon: Icon(Icons.attach_money),
                  ),
                ],
                selected: {_currency},
                onSelectionChanged: (selection) =>
                    setState(() => _currency = selection.first),
              ),
              const SizedBox(height: 20),
              _StakeField(
                controller: _stakeController,
                isMoney: _isMoney,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 24),
              Text(
                'Players (${_selectedMemberIds.length} selected)',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Pick at least two. One of them will win.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              for (final member in members)
                CheckboxListTile(
                  value: _selectedMemberIds.contains(member.id),
                  onChanged: (checked) => setState(() {
                    if (checked ?? false) {
                      _selectedMemberIds.add(member.id);
                    } else {
                      _selectedMemberIds.remove(member.id);
                    }
                  }),
                  secondary: MemberAvatar(
                    identifier: member.identifier,
                    name: member.name,
                  ),
                  title: Text(member.name),
                  controlAffinity: ListTileControlAffinity.trailing,
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _canCreate && !_saving ? _create : null,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create bet'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The stake input, which changes shape with the currency: a numeric dollar
/// field for money, a free-text field for a chore or favor.
class _StakeField extends StatelessWidget {
  const _StakeField({
    required this.controller,
    required this.isMoney,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool isMoney;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: isMoney
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      textCapitalization:
          isMoney ? TextCapitalization.none : TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: 'Stake',
        prefixText: isMoney ? '\$ ' : null,
        hintText: isMoney ? '10.00' : 'e.g. does the dishes for 3 days',
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => onChanged(),
    );
  }
}

/// Shown when the roster is too small to form a competition (needs 2+ people).
class _NotEnoughMembers extends StatelessWidget {
  const _NotEnoughMembers();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.group_add_outlined,
              size: 64,
              color: theme.colorScheme.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              'Add more people first',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'A competition needs at least two players. Add them on the Roster '
              'tab, then come back.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
