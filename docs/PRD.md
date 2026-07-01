# Tally — Product Requirements Document

**Status:** Draft v0.1 (concept)
**Last updated:** 2026-07-01
**Owner:** Sean Danielson

---

## 1. Summary

Tally is a mobile app that lets a household place playful, low-stakes bets against
any "currency" — chores, favors, or a money IOU. It digitizes a behavior households
already do informally and gives it structure: make the bet, resolve it, track who
owes what, and keep score over time.

Tally is **not** a gambling app. It never holds, moves, or processes money. When money
is the wager, it is recorded as an IOU only.

## 2. Problem

Households constantly make informal bets ("loser does the dishes," "I bet it rains
on the BBQ"). These bets are fun and social but:

- get **forgotten** before they're settled,
- get **disputed** because no one agreed on the outcome up front,
- have **no running record** of who's won, lost, or still owes.

There's no lightweight, playful home for this. General betting/gambling apps are
heavyweight, money-centric, and legally fraught; note-taking and chore apps miss the
competitive, social spark.

## 3. Goals & non-goals

### Goals
- Make it effortless to post, join, and resolve a household bet.
- Maintain a shared ledger of outstanding wagers ("who owes what").
- Keep a persistent standings/leaderboard to sustain rivalry across many bets.
- Support flexible wager currencies: chores, favors, and money-as-IOU.
- Nail the multi-person activation loop (invite → join → first bet).

### Non-goals (v1)
- **Handling real money.** No payments, escrow, payouts, or wallets. IOU tracking only.
- **Public / stranger betting.** Tally is for known, trusted groups only.
- **Odds, bookmaking, or house edge.** No probabilistic betting mechanics.
- **Cross-household social network / feed.** Growth is via direct invite, not virality.

## 4. Target users

| Segment | Context | Tone implications |
|---------|---------|-------------------|
| Roommates / friends | Adults sharing a place; sports, chores, rivalries | Snarkier; money IOUs more common |
| Couples | Two people; playful-competitive | Romantic-competitive; "loser cooks" |
| Families with kids | Parents + children; chores, rewards, screen-time | Kid-friendly; safety-conscious |

v1 targets all three with a playful-but-neutral tone; copy can specialize later.

## 5. Core concepts / data model (conceptual)

- **Household** — a named group of members. Has an invite code / link.
- **Member** — a person in a household (name, avatar, win count).
- **Bet** — title, optional description, wager type, stake description, participants,
  status (`open` → `resolved`), winner, timestamps.
- **Wager type** — `chore` | `favor` | `money` (money is an IOU string/amount, tracked only).
- **Ledger entry** — derived from resolved bets: `{ from, to, item, sourceBet }`; can be
  marked `settled`.
- **Standings** — aggregate win counts per member, per household, optionally per "season."

## 6. Core user flows

### 6.1 Onboarding & invite (the activation engine)
1. Welcome → choose **Start a house** or **Join with a code**.
2. **Start a house:** name the house + yourself → create.
3. **Invite:** show invite code + shareable link; prompt to invite at least one person
   (skippable, but the default path pushes it).
4. **Seed a first bet:** offer to post a starter bet so the house isn't empty when
   invitees arrive.
5. Done → land in the app with pending-invite state visible.

- **Join path:** enter code + name → land directly on an existing open bet with a
  "Take the bet" call to action (invitee's first experience is action, not an empty room).
- **Requirement:** invite links must support **deferred deep linking** — a new invitee
  without the app installed taps the link → App Store → installs → drops straight into
  the correct household. Losing people at the install seam kills activation.

### 6.2 Create a bet
Title → wager type (chore/favor/money) → stake description → pick participants → post
to the household.

### 6.3 Resolve a bet
Open bet → "Who won?" → select winner. **Dispute handling:** outcome must be confirmed
before it hits the ledger (default: losing participant(s) confirm). This prevents
one-sided declarations from causing household arguments. Exact confirmation model is an
open question (see §10).

### 6.4 Ledger & settle up
View outstanding wagers ("Sam owes Alex: cooks dinner Friday"). Tap **Settle** to mark
an item paid/done. For money IOUs, an optional **Settle up** action may deep-link to a
third-party payment app (Venmo/PayPal) — Tally never processes the transfer itself.

### 6.5 Standings
Per-household leaderboard of win counts with simple visual ranking.

## 7. Notifications (retention)

Push notifications are core to turning one-time setup into a weekly habit:
- "Alex posted a bet — you in?"
- "Someone joined your house."
- "Sam confirmed you won — added to the ledger."
- Gentle nudges for unsettled ledger items.

## 8. Monetization

Realistic expectation: a small-audience, low-frequency casual app. Target is modest
side income (order of a couple hundred USD/month), gated primarily by distribution,
not by pricing.

**Model:** free app + optional **Tally Pro** upgrade. The core loop (bet, resolve,
settle up, ledger, standings) is **free forever**. Pro sells *more*, never *access*:

- Unlimited members & households (free caps at ~4 members, 1 household).
- Full history & season stats (free = last ~30 days).
- Recurring / scheduled bets + richer reminders.
- Themes, custom avatars, win animations.

**Pricing direction:** favor a one-time **Lifetime unlock (~$19.99)** and/or a
**Yearly (~$14.99)** tier over monthly (low-frequency apps churn hard on monthly subs).
Paid-to-download is avoided — free install + in-app upgrade converts better because
users can try before buying.

**Paywall placement:** trigger on *expansion* moments (inviting a 5th member, scrolling
past the history window, tapping "make recurring") — never on first launch, never
blocking a bet.

**Tip jar:** a "Buy me a coffee" / donation link. Treated as a nice-to-have signal,
not a revenue strategy.

**Explicitly out of scope:** taking a cut of real-money bets (would make Tally a
gambling operator — licensing, KYC, legal exposure, app-store rejection). Ads (poor UX
fit, negligible revenue at this scale).

### Rough revenue math
After ~30% store cut: a $14.99/yr sub nets ~$10.50; a $4.99 one-time unlock nets ~$3.50.
"~$200/month" ≈ ~20 new annual subscribers/month (compounding via renewals) **or**
~55–60 one-time unlocks/month (sustained by fresh installs). The binding constraint is
top-of-funnel installs, which is why the activation/invite loop (§6.1) is the real
revenue lever.

## 9. Success metrics

- **Activation:** % of new households that reach ≥2 members and ≥1 resolved bet.
- **Engagement:** bets posted per active household per week; weekly active households.
- **Retention:** week-4 household retention.
- **Virality:** invites sent per household; invite → join conversion.
- **Monetization:** free → Pro conversion %; revenue/month.

## 10. Open questions

1. **Dispute resolution model** — loser confirms? All participants confirm? Majority
   vote? Neutral "referee" role? Default proposed: losing participant(s) confirm.
2. **Asymmetric stakes** — can two people wager different things ("my dish duty vs.
   your $10")? Likely yes, but adds ledger complexity.
3. **Money IOU representation** — free-text vs. structured amount + currency.
4. **Broadening beyond one household** — friend groups, sports crews, office pools raise
   the revenue ceiling but change tone/scope. Post-v1 consideration.
5. **Kid safety** — for the families segment, what constraints on money wagers, invites,
   and content?

## 11. Proposed v1 scope

Strip to the loop that proves the fun:

**In:** create household, invite (with deferred deep link), join, post bet
(chore/favor/money), resolve with confirmation, ledger with settle, standings, core
push notifications.

**Out (fast-follow):** Pro tier & paywall, recurring bets, themes, season stats,
payment-app deep link for settle-up, cross-household framing.

## 12. Platform / tech direction (proposed, not decided)

- Cross-platform mobile via **Expo / React Native** (single codebase, fast iteration).
- Backend for households, membership, bets, and push — options include a managed
  backend (e.g. Firebase/Supabase) to minimize ops for a solo/hobby build.
- Deferred deep linking for invites (e.g. a universal-link solution).

*(Tech stack is a proposal for discussion, not a committed decision.)*
