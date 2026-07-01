# Tally

> Settle it with a bet. A playful household betting app where you wager chores, favors, or an IOU — loser does the dishes.

Tally turns the informal bets households already make ("loser cooks tonight," "I bet it rains on the BBQ") into a shared, tracked, low-stakes game. You bet against **any currency you want** — chores, favors, movie-pick rights, or a money IOU — and the app keeps a running ledger of who owes what and a standings board of who's winning.

It is deliberately **not** a gambling app. Tally never holds or moves money. When money is the wager, it's tracked as an IOU only; settling up happens between people, offline or through their own payment app.

## Why it exists

Households already bet informally all the time — it's fun, competitive, and social. But those bets are forgotten, disputed, or never settled. Tally gives that behavior a home: a place to make the bet official, resolve it, and keep score. It works for roommates, couples, and families alike.

## The core loop

1. **Post a bet** — name it, pick a wager type (chore / favor / money IOU), set what's on the line, choose who's in.
2. **Everyone's in** — participants see the bet and join.
3. **Resolve** — someone declares the outcome; the others confirm.
4. **Settle up** — the result lands in the shared ledger and updates the standings.

A running **ledger** ("Sam owes Alex: cooks dinner Friday") is the retention engine — it gives people a reason to come back and settle up. A **standings** board keeps the rivalry alive across many bets.

## Wager currencies

| Type | Example | Notes |
|------|---------|-------|
| Chore | Loser does dishes for 3 days | The default, most-used template |
| Favor | Loser picks up takeout / winner picks the movie | Open-ended, playful |
| Money (IOU) | $10 IOU | **Tracked only** — Tally never moves cash |

## Who it's for

- **Roommates / friends** — sports, chores, petty rivalries.
- **Couples** — "loser cooks," date-night picks.
- **Families with kids** — chores, rewards, screen-time (kid-friendly tone).

## Design principles

- **Keep the core loop free.** Bet → resolve → settle up is free forever. Nothing that makes the app *work* sits behind a paywall.
- **Playful, never accounting.** The moment it feels like bookkeeping, it's dead. Tone and delight carry weight.
- **Never touch money.** Tracking-only keeps Tally out of gambling regulation, payment processing, and app-store policy trouble.
- **The invite is part of setup.** A betting app with one person is useless — getting a second person in fast is the whole activation game.

## Status

Early concept. Interactive prototypes of the core loop, the Pro paywall, and the onboarding/invite flow have been built. This repo currently holds the product docs; the app itself is not yet scaffolded.

See [`docs/PRD.md`](docs/PRD.md) for the full product requirements document.
