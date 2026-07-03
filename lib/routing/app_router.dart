import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/bets/bets_screen.dart';
import '../features/bets/create_competition_screen.dart';
import '../features/bets/create_proposition_screen.dart';
import '../features/ledger/ledger_screen.dart';
import '../features/roster/roster_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/standings/standings_screen.dart';

/// Top-level route paths, kept in one place so pushed screens in later slices
/// can reference them without stringly-typed drift.
abstract final class Routes {
  static const bets = '/bets';
  static const newCompetition = '/bets/new-competition';
  static const newProposition = '/bets/new-proposition';
  static const ledger = '/ledger';
  static const standings = '/standings';
  static const roster = '/roster';
}

/// The app's [GoRouter], exposed through Riverpod so future routes can react to
/// app state. A [StatefulShellRoute] gives each tab an independent navigator.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.bets,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.bets,
                builder: (context, state) => const BetsScreen(),
                routes: [
                  GoRoute(
                    path: 'new-competition',
                    builder: (context, state) =>
                        const CreateCompetitionScreen(),
                  ),
                  GoRoute(
                    path: 'new-proposition',
                    builder: (context, state) =>
                        const CreatePropositionScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.ledger,
                builder: (context, state) => const LedgerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.standings,
                builder: (context, state) => const StandingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.roster,
                builder: (context, state) => const RosterScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
