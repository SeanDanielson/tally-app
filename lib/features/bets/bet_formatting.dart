import '../../core/database/database.dart';

/// Presentation helpers for bets. The one place that turns a bet's stored stake
/// (cents, or free text) and currency into human-readable strings, so the
/// storage convention (money as whole cents) never leaks into widgets.
abstract final class BetFormatting {
  /// A short human label for a wager [currency].
  static String currencyLabel(WagerCurrency currency) => switch (currency) {
        WagerCurrency.chore => 'Chore',
        WagerCurrency.favor => 'Favor',
        WagerCurrency.money => 'Money',
      };

  /// Formats a whole-[cents] amount as a dollar string, e.g. 1050 -> "\$10.50".
  static String formatCents(int cents) {
    final dollars = cents ~/ 100;
    final remainder = (cents % 100).toString().padLeft(2, '0');
    return '\$$dollars.$remainder';
  }

  /// The stake as a single readable line: the dollar amount for a money bet, or
  /// the free-text stake for a chore/favor bet.
  static String stakeSummary(Bet bet) {
    if (bet.currency == WagerCurrency.money) {
      return formatCents(bet.stakeAmountCents ?? 0);
    }
    return bet.stakeText ?? '';
  }

  /// Parses a user-entered dollar [input] into whole cents, or null if it is
  /// not a valid positive money amount. Accepts "10", "10.5", "10.50", "\$10".
  static int? parseDollarsToCents(String input) {
    final cleaned = input.trim().replaceAll('\$', '').replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value <= 0) return null;
    // Round to the nearest cent to avoid binary floating-point drift.
    return (value * 100).round();
  }

  /// Renders a Proposition side [label] (e.g. "Yes") as it reads in the
  /// Ledger/resolve flows, e.g. "Yes-side".
  static String sideLabel(String label) => '$label-side';
}
