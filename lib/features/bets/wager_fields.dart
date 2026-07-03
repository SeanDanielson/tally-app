import 'package:flutter/material.dart';

import '../../core/database/database.dart';

/// The wager-currency picker shared by every bet create flow: chore, favor, or
/// money.
class WagerCurrencySelector extends StatelessWidget {
  const WagerCurrencySelector({
    super.key,
    required this.currency,
    required this.onChanged,
  });

  final WagerCurrency currency;
  final ValueChanged<WagerCurrency> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<WagerCurrency>(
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
      selected: {currency},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

/// The stake input shared by every bet create flow, which changes shape with
/// the currency: a numeric dollar field for money, a free-text field for a
/// chore or favor.
class StakeField extends StatelessWidget {
  const StakeField({
    super.key,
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
