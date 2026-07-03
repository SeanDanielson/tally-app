import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../roster/member_identifier.dart';
import '../roster/roster_providers.dart';
import 'bet_formatting.dart';
import 'bets_providers.dart';
import 'wager_fields.dart';

/// Create flow for a Proposition bet: a question people take sides on (e.g.
/// "will it rain on the BBQ?"), distinct from Competition's one-winner flow.
///
/// The member gives it a title, picks the wager currency (chore / favor /
/// money), enters the stake, names the two sides (e.g. "Yes"/"No"), and
/// assigns each participant to one of them. On create the bet is live
/// immediately — there is no accept/join step — and the screen pops back to
/// the Bets list, which updates reactively.
class CreatePropositionScreen extends ConsumerStatefulWidget {
  const CreatePropositionScreen({super.key});

  @override
  ConsumerState<CreatePropositionScreen> createState() =>
      _CreatePropositionScreenState();
}

class _CreatePropositionScreenState
    extends ConsumerState<CreatePropositionScreen> {
  final _titleController = TextEditingController();
  final _stakeController = TextEditingController();
  final _sideALabelController = TextEditingController(text: 'Yes');
  final _sideBLabelController = TextEditingController(text: 'No');
  WagerCurrency _currency = WagerCurrency.chore;
  final _sideByMemberId = <int, PropositionSide>{};
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _stakeController.dispose();
    _sideALabelController.dispose();
    _sideBLabelController.dispose();
    super.dispose();
  }

  bool get _isMoney => _currency == WagerCurrency.money;

  bool get _sideAHasMember =>
      _sideByMemberId.values.contains(PropositionSide.sideA);
  bool get _sideBHasMember =>
      _sideByMemberId.values.contains(PropositionSide.sideB);

  /// The form is valid when there is a title, both side labels, a valid stake
  /// for the chosen currency, and at least one participant on each side.
  bool get _canCreate {
    if (_titleController.text.trim().isEmpty) return false;
    if (_sideALabelController.text.trim().isEmpty) return false;
    if (_sideBLabelController.text.trim().isEmpty) return false;
    if (!_sideAHasMember || !_sideBHasMember) return false;
    if (_isMoney) {
      return BetFormatting.parseDollarsToCents(_stakeController.text) != null;
    }
    return _stakeController.text.trim().isNotEmpty;
  }

  Future<void> _create() async {
    if (!_canCreate || _saving) return;
    setState(() => _saving = true);
    try {
      final sideAMemberIds = [
        for (final entry in _sideByMemberId.entries)
          if (entry.value == PropositionSide.sideA) entry.key,
      ];
      final sideBMemberIds = [
        for (final entry in _sideByMemberId.entries)
          if (entry.value == PropositionSide.sideB) entry.key,
      ];
      await ref.read(betsRepositoryProvider).createProposition(
            title: _titleController.text,
            currency: _currency,
            stakeText: _isMoney ? null : _stakeController.text,
            stakeAmountCents: _isMoney
                ? BetFormatting.parseDollarsToCents(_stakeController.text)
                : null,
            sideALabel: _sideALabelController.text,
            sideBLabel: _sideBLabelController.text,
            sideAMemberIds: sideAMemberIds,
            sideBMemberIds: sideBMemberIds,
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
      appBar: AppBar(title: const Text('New Proposition')),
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
                  hintText: 'e.g. Will it rain on the BBQ?',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              Text('Wager', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              WagerCurrencySelector(
                currency: _currency,
                onChanged: (currency) => setState(() => _currency = currency),
              ),
              const SizedBox(height: 20),
              StakeField(
                controller: _stakeController,
                isMoney: _isMoney,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 24),
              Text('Sides', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _sideALabelController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Side A',
                        hintText: 'e.g. Yes',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _sideBLabelController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Side B',
                        hintText: 'e.g. No',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Who\'s on which side?',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Assign at least one person to each side.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              for (final member in members)
                _MemberSideRow(
                  member: member,
                  sideALabel: _sideALabelController.text.trim().isEmpty
                      ? 'Side A'
                      : _sideALabelController.text.trim(),
                  sideBLabel: _sideBLabelController.text.trim().isEmpty
                      ? 'Side B'
                      : _sideBLabelController.text.trim(),
                  selected: _sideByMemberId[member.id],
                  onSelected: (side) => setState(() {
                    if (side == null) {
                      _sideByMemberId.remove(member.id);
                    } else {
                      _sideByMemberId[member.id] = side;
                    }
                  }),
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

/// A roster row letting a member be tapped onto Side A, Side B, or neither.
class _MemberSideRow extends StatelessWidget {
  const _MemberSideRow({
    required this.member,
    required this.sideALabel,
    required this.sideBLabel,
    required this.selected,
    required this.onSelected,
  });

  final Member member;
  final String sideALabel;
  final String sideBLabel;
  final PropositionSide? selected;
  final ValueChanged<PropositionSide?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          MemberAvatar(identifier: member.identifier, name: member.name),
          const SizedBox(width: 12),
          Expanded(child: Text(member.name)),
          ChoiceChip(
            label: Text(sideALabel),
            selected: selected == PropositionSide.sideA,
            onSelected: (isSelected) => onSelected(
              isSelected ? PropositionSide.sideA : null,
            ),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: Text(sideBLabel),
            selected: selected == PropositionSide.sideB,
            onSelected: (isSelected) => onSelected(
              isSelected ? PropositionSide.sideB : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when the roster is too small to form a proposition (needs 2+ people).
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
              'A proposition needs at least two people — one for each side. '
              'Add them on the Roster tab, then come back.',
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
