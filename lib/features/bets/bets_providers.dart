import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/providers/app_providers.dart';

/// The live list of open (unresolved) bets with their participants, streamed
/// straight from Drift. The Bets tab watches this, so a newly created bet shows
/// up immediately without a manual refresh.
final openBetsProvider = StreamProvider<List<BetWithParticipants>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.watchOpenBets();
});

/// Thin write-side facade over the database for bet mutations, mirroring the
/// roster's repository. The UI never touches [AppDatabase] directly; reads flow
/// through [openBetsProvider], this is only the command side.
final betsRepositoryProvider = Provider<BetsRepository>((ref) {
  return BetsRepository(ref.watch(appDatabaseProvider));
});

/// Write operations on bets.
class BetsRepository {
  BetsRepository(this._database);

  final AppDatabase _database;

  /// Creates a live Competition bet. See [AppDatabase.createCompetition] for
  /// the stake/currency contract.
  Future<int> createCompetition({
    required String title,
    required WagerCurrency currency,
    String? stakeText,
    int? stakeAmountCents,
    required List<int> participantMemberIds,
  }) {
    return _database.createCompetition(
      title: title,
      currency: currency,
      stakeText: stakeText,
      stakeAmountCents: stakeAmountCents,
      participantMemberIds: participantMemberIds,
    );
  }

  /// Resolves a Competition bet, naming [winnerMemberId] the winner. See
  /// [AppDatabase.resolveCompetition] for the debt/standings contract.
  Future<void> resolveCompetition({
    required int betId,
    required int winnerMemberId,
  }) {
    return _database.resolveCompetition(
      betId: betId,
      winnerMemberId: winnerMemberId,
    );
  }

  /// Creates a live Proposition bet. See [AppDatabase.createProposition] for
  /// the stake/currency/sides contract.
  Future<int> createProposition({
    required String title,
    required WagerCurrency currency,
    String? stakeText,
    int? stakeAmountCents,
    required String sideALabel,
    required String sideBLabel,
    required List<int> sideAMemberIds,
    required List<int> sideBMemberIds,
  }) {
    return _database.createProposition(
      title: title,
      currency: currency,
      stakeText: stakeText,
      stakeAmountCents: stakeAmountCents,
      sideALabel: sideALabel,
      sideBLabel: sideBLabel,
      sideAMemberIds: sideAMemberIds,
      sideBMemberIds: sideBMemberIds,
    );
  }

  /// Resolves a Proposition bet, declaring [winningSide] the winner. See
  /// [AppDatabase.resolveProposition] for the debt/standings contract.
  Future<void> resolveProposition({
    required int betId,
    required PropositionSide winningSide,
  }) {
    return _database.resolveProposition(betId: betId, winningSide: winningSide);
  }
}
