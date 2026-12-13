# Win rates measured on Dec 13: the Warden's four trials

Rows: `docs/design/sim/dec13/final.md` (the tuning in the game), and `round1.md` to `round4b.md` (the search). Tool:
`GAMES=40 bash tools/run_dec13_sims.sh <round> --decks=on,third,quarter,rebuilt` (one batch per trial, none stopped by the
20-minute limit, 0 script errors; log `_logs/dec13/sims.log`). The hero is the model's level 24 player (the vault's level band),
46 cards, about 11 HP, played by the planning AI; the Warden plays with a postgame boss's full hand. 40 games per row, so read a
row as plus or minus about 15 points.

The hero's decks:

- **On-Path**: a two-Path deck, half of it the trial's Path (23 of 46 cards playable, 9 of them Infrastructure).
- **A third**: a two-Path deck of the two *other* Paths with 15 cards of the trial's Path put in (6 Infrastructure, 9 cheap units).
- **A quarter**: the same with 12 cards (5 Infrastructure).
- **Rebuilt**: a deck of the trial's Path only, as a player who rebuilds for the trial would bring.

## The tuning in the game

| Trial | Warden | Guardians, one each turn | On-Path | A third | A quarter | Rebuilt |
|---|---:|---|---:|---:|---:|---:|
| Beefcake | 14 HP, light deck (22 cards) | Gym Bro x6, then Late-ish Courier (both have Hustle) | 58% | **45%** | 50% | 83% |
| Gourmand | 18 HP, full deck (30) | Sashimi Weenie x2, Meatloaf Golem x2, Cake Golem x2, Chef's Masterpiece Golem x2, Wedding Cake Colossus | 38% | **53%** | 15% | 70% |
| Refusemancer | 22 HP, full deck (30) | Rat, Goat, Poo Golem x2, Compost Golem x2, Chef's Masterpiece Golem | 65% | **40%** | 23% | 83% |
| Necrocrat | 22 HP, full deck (30) | Zombie Temp x2, Zombie Rat x2, Patchwork Body x2, Failed Experiment | 90% | **50%** | 50% | 95% |

The bold column is the brief's test (a mostly-two-Path deck, about a third of it playable): 40 to 53% in every trial, so
**no trial is a wall for that player**, and none is a walkover. Rebuilding the deck for the trial is worth 20 to 45 points.

Flags:

- **Gourmand with a quarter playable: 15%.** The nearest thing to a wall. The Gourmand ladder ends in the 6/6 and 8/8 golems, and
  a thin splash runs out of cards before then. Its on-Path row (38%) reads lower than its third row (53%); with 40 games that is
  inside the noise, but it says the same thing: this trial is decided by whether the hero ends it before turn 8.
- **Refusemancer with a quarter playable: 23%.** Hard, not a wall.
- **Beefcake is the lightest Warden by far** (14 HP, 1/1 and 2/1 guardians, a 22-card deck). Anything heavier and the guardians'
  Hustle (they attack the turn they arrive) ends the fight before the hero's third turn: with 22 HP and the full ladder a
  third-playable deck won 10%, an on-Path deck 27% (round 4).

## What moved the numbers (rounds 1 to 4)

1. **The opening hand.** In a trial the hero's opening hand is made to hold 3 Infrastructure and 3 other cards of the trial's
   Path when the deck has them (in a hand of five: 3 and 2). Without it a third-playable deck won 3%; with it 37% (same Warden).
   Dead draws, not the Warden's HP, decide these fights: on a loss the Warden is usually near full health.
2. **Which cards of the Path the player brings.** A splash of the Path's dearest cards won 0% (Necrocrat, round 1); the same
   number of cheap units won 95% against the same weak Warden (round 3). A player who puts 15 sensible cards in passes; one who
   happens to own only the Path's big cards does not.
3. **The Warden's strength.** Against the first draft's weak Warden (10 HP, small guardians) every deck won 95 to 100% in three
   of four trials (round 3). Against the old fight's strength (22 HP, full ladder, 30-card deck) the third-playable deck won
   10% (Beefcake), 37% (Gourmand), 43% (Refusemancer), 53% (Necrocrat) (round 4). The tuning in the game sits between, per trial.
4. **The old single fight, for scale:** a two-Path on-Path deck won 5% of trials at the old strength before the opening-hand
   rule, and a deck rebuilt in the Path 70%.

## How the off-Path trials feel (decision material)

- With a third of the deck playable the hero plays about one card a turn and holds a hand of four or five dimmed cards. It
  works as a puzzle ("what can I do with only these") and wins about half the time, but two draws in three do nothing. A
  player who does not rebuild will feel the trial is about luck of the draw; one who does will find it fair.
- A deck with **no** cards of the Path cannot play a card at all. Nothing stalls (the turn ends, the fight is lost in about six
  turns), but the game does not stop the player from walking in. The picker says the rule; it does not count the deck's cards.
- Pathless cards cannot be played (the strict reading). They are roughly one card in ten of a typical deck.
- The four trials are not the same difficulty for the same effort: Necrocrat is the kindest, Gourmand the swingiest.
