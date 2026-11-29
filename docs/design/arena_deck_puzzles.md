# Octavia's deck-building puzzles (the Shuffle House's Puzzle Tables)

Nov 26 night, Part A2 (brief `docs/prompts/opus_nov26_night_v2.md`). Five harder puzzles, one in each level of the arena quest line, presented by Octavia Eightfold at a new door of the Shuffle House's menu, **Puzzle Tables**. Code: `core/arena/deck_puzzles.gd`; data: `data/arena/deck_puzzles.json` (written by `tools/nov26n_deck_puzzles.py`, which also writes each puzzle's rules to `data/encounters/modifiers.json` and `encounter_scripts.json` under `arena:<id>`); sims: `tools/deck_puzzle_sim.gd` (`bash tools/run_deck_puzzle_sims.sh`); test: `tests/test_nov26n_deck_puzzles.gd`.

## The rules of every puzzle

- **The opponent plays no cards.** Its deck is 60 basic Infrastructure, so its draws never matter; everything it does comes from its house rules and timed moments, listed in full in its "Before the fight" panel. Its search has no time cut-off and makes no mistakes (Boss skill, deterministic), so the same board gets the same answer every time. Three puzzles add a new house rule, **Always Block** (`Modifier.Kind.ALWAYS_BLOCK`): its units block every attacker they legally can, strongest attacker first (a blocker that survives, else the sturdiest), so a wall is a wall and the same wall every attempt.
- **The player always goes first**, so a bout depends only on the player's own deck order. The same rules are in effect every attempt.
- **The player brings their own deck, gear and items**, as in any main-game fight (the deck check runs before the bout).
- **Unlimited retries, no entry fee.** The first win pays the prize; a replay pays nothing (a deterministic bout would be a farm).
- **Nov 29 (the owner):** no prize follows the Path the player chose at the start (table 2 paid "your Path's Pack"; it pays one pack of each Path), the prizes rise table by table, and **table 5 was reworked**: Hal no longer folds at seven units and no longer sweeps the felt for 2; each of his turns he destroys one of your non-Infrastructure cards, named by a fixed shuffle (`HousePick`). With a Pit Boss every turn no deck of the sim won a game (0 of 156), so the Pit Boss comes every SECOND turn and Hal has 44 HP (it was 52). Walls and a burn rush were tried as exploits and lost every game; they are not listed.
- **Order:** each table opens when the one before it is won (the first with the Shuffle House; the fifth also waits for Primm). Winning a table is the last step of its arena quest, so a save that finished a quest before tonight keeps it finished and can still play the table.

## The five tables

| # | Table | Opponent | Arena quest (level) | Player level | The weakness to find | Prize |
|---:|---|---|---|---:|---|---|
| 1 | **The Tea Garden Grows** | Madame Darjeeling | arena_open_table | 14 | the snowball: kill the sprouts while they are small (cheap removal, Toxic blockers, bounce: a token sent back is gone) | 150 gold, 120 XP, a General Pack |
| 2 | **Behind the Velvet Rope** | Maurice, Head of Security | arena_spin_the_wheel | 16 | a wall of 1/4 blockers: a board wipe (4 damage to every unit, or destroy them all) clears the lot | 200 gold, 160 XP, one pack of each Path (four Path Packs) |
| 3 | **The Last Ride** | Dizzy Lizzie, Carousel Queen | arena_high_rollers | 18 | a clock and a ground wall: damage that is never blocked (Flying, Elusive, damage straight to her) wins before her turn 7 | 300 gold, 220 XP, a Gilded General Pack, 2 x General Pack II |
| 4 | **The Confetti Cannon** | Tilda Tinsel, Confetti Cannoneer | arena_two_of_a_kind | 20 | a rule that cuts both ways: the cannon kills your small units too, and every unit of yours that dies costs HER 2 HP | 400 gold, 280 XP, 2 x Gilded General Pack, a General Pack II |
| 5 | **All In** | "Honest" Hal Lowball | arena_full_house | 23 | he removes exactly one card a turn: go wide with cheap bodies and tokens (each loss is a 1/1), lean on the Infrastructure he cannot touch, bring things back from the Refuse Pile, or end it before the Pit Bosses pile up | 600 gold, 400 XP, 2 x Prismatic Pack, 2 x Gilded General Pack |

## 1. The Tea Garden Grows (Madame Darjeeling)

*One sprout a turn, and every one of them grows by two. By teatime they are taller than the house.*  Octavia's hint: "Every great oak was a sprout once, darling. The trick is to weed the garden before it learns to bite."

**HP 56.** House rules:

- **The House Plays No Cards** (hers): Madame Darjeeling's deck is all Infrastructure: no card is ever played from it. Everything that happens is on this list, the same way, in the same order, every time you sit down.
- **Steeping** (hers): At the start of each of her turns, every unit she controls gets +2/+2 for good.
- **Wild Growth** (hers): Her sprouts never block: they only grow, and charge.
- **Deep Roots** (hers): Her sprouts have Bulldoze: whatever a blocker can't soak goes through to you.
- **Tea Time** (hers): Then, each of her turns, a new 1/1 Tea Sprout comes up (it grows from her next turn on).

**The weakness:** the snowball: kill the sprouts while they are small (cheap removal, Toxic blockers, bounce: a token sent back is gone).

**Simulated** (`docs/design/sim/nov26n/puzzles_final_deckpuzzle_tea_garden.md`, 12 games a deck (table 2: 8), seeds 8100+; the sim's player is the planning AI at Elite skill with its level's gear, or the gear listed):

| Puzzle | Deck | Kind | L | Won | Turns (wins) | HP left (wins) | Foe HP left (losses) |
|---|---|---|---:|---:|---:|---:|---:|
| The Tea Garden Grows | Exploit: Weed Whacker (Beefcake removal) | exploit | 14 | **10/12** | 8.5 | 8.8 | 23.0 |
| The Tea Garden Grows | Exploit: Garden Pests (Refusemancer traps) | exploit | 14 | **7/12** | 9.4 | 14.7 | 44.6 |
| The Tea Garden Grows | Exploit: Kitchen Traps (Gourmand) | exploit | 14 | **4/12** | 10.8 | 10.5 | 32.0 |
| The Tea Garden Grows | Late: Beefcake Titans (L25) | late | 25 | **2/12** | 8.0 | 17.5 | 23.0 |
| The Tea Garden Grows | Late: Necrocrat Board Control (L25) | late | 25 | **12/12** | 9.0 | 18.1 | - |
| The Tea Garden Grows | Late: Gourmand Golem Kitchen (L25) | late | 25 | **11/12** | 8.6 | 21.4 | 43.0 |
| The Tea Garden Grows | Late: Refusemancer Heap (L25) | late | 25 | **12/12** | 7.5 | 20.0 | - |
| The Tea Garden Grows | Reference: Beefcake L14 | reference | 14 | **1/12** | 8.0 | 12.0 | 21.2 |
| The Tea Garden Grows | Reference: Necrocrat L14 | reference | 14 | **6/12** | 9.7 | 14.2 | 24.5 |
| The Tea Garden Grows | Reference: Gourmand L14 | reference | 14 | **6/12** | 8.2 | 12.3 | 23.2 |
| The Tea Garden Grows | Reference: Refusemancer L14 | reference | 14 | **4/12** | 7.0 | 16.8 | 18.1 |

**The decks** (every list is 45+ cards within the copy caps of its level):

- **Exploit: Weed Whacker (Beefcake removal)** (L14): 3x B-03, 3x B-36, 3x B-15, 3x B-10, 3x B-34, 3x B-24, 3x B-07, 3x B-06, 3x B-12, 3x B-19, 16x BAS-B.
- **Exploit: Garden Pests (Refusemancer traps)** (L14): 3x R-12, 3x R-14, 3x R-15, 3x R-07, 3x R-09, 3x R-05, 3x R-06, 3x R-21, 3x R-19, 3x R-22, 16x BAS-R.
- **Exploit: Kitchen Traps (Gourmand)** (L14): 3x G-24, 3x G-17, 3x G-16, 3x G-35, 3x G-05, 3x G-04, 3x G-23, 3x G-06, 3x G-07, 2x G-20, 17x BAS-G.
- **Late: Beefcake Titans (L25)** (L25): 3x B-28, 3x B-13, 3x B-38, 3x B-27, 3x B-29, 3x B-37, 3x B-11, 3x B-26, 3x B-25, 3x B-21, 2x B-32, 2x B-30, 3x B-34, 18x BAS-B. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Necrocrat Board Control (L25)** (L25): 3x N-29, 3x N-34, 3x N-15, 3x N-28, 3x N-23, 3x N-03, 3x N-07, 3x N-26, 3x N-06, 3x N-38, 3x N-35, 2x N-27, 2x N-32, 3x INF-02, 15x BAS-N. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Gourmand Golem Kitchen (L25)** (L25): 2x G-33, 3x G-28, 2x G-30, 1x G-32, 3x G-29, 3x G-27, 3x G-12, 3x G-22, 3x G-08, 3x G-25, 2x G-26, 3x G-20, 3x G-05, 16x BAS-G. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Refusemancer Heap (L25)** (L25): 2x R-33, 2x R-30, 2x R-29, 3x R-36, 3x R-28, 2x R-27, 3x R-35, 3x R-22, 3x R-25, 3x R-09, 3x R-07, 3x R-05, 16x BAS-R. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Reference decks**: each Path's `ProgressionModel.reference_deck` at L14 with `equipment_for` / `items_for` of that level.

**A recorded winning line** (Exploit: Weed Whacker (Beefcake removal), the player's shuffle seed 8101, won on turn 9; the test replays it):

```
turn 0 begins: you 19 HP, Madame Darjeeling 56 HP; her side: nothing; your side: nothing
turn 1 begins: you 19 HP, Madame Darjeeling 56 HP; her side: nothing; your side: nothing
turn 2 begins: you 19 HP, Madame Darjeeling 56 HP; her side: Tea Sprout 1/1; your side: nothing
turn 2: you use an item
turn 3 begins: you 19 HP, Madame Darjeeling 56 HP; her side: Tea Sprout 1/1; your side: nothing
turn 3, you: plays Overclocked Mill Worker
turn 4 begins: you 19 HP, Madame Darjeeling 56 HP; her side: Tea Sprout 3/3, Tea Sprout 1/1; your side: Overclocked Mill Worker 4/4
turn 4, you: plays Leg Day Survivor
turn 4, you: attacks with Overclocked Mill Worker, Leg Day Survivor
turn 4, Madame Darjeeling: attacks with Tea Sprout
turn 5 begins: you 14 HP, Madame Darjeeling 46 HP; her side: Tea Sprout 5/5, Tea Sprout 3/3, Tea Sprout 1/1; your side: Overclocked Mill Worker 4/4, Leg Day Survivor 6/2
turn 5: you use an item
turn 5, you: plays Hammer Thrower
turn 5, you: uses a resource
turn 5, you: attacks with Overclocked Mill Worker, Leg Day Survivor
turn 5, Madame Darjeeling: attacks with Tea Sprout, Tea Sprout
turn 5, you: Hammer Thrower blocks Tea Sprout
turn 6 begins: you 9 HP, Madame Darjeeling 35 HP; her side: Tea Sprout 7/7, Tea Sprout 3/3, Tea Sprout 1/1; your side: Overclocked Mill Worker 4/4, Leg Day Survivor 6/2
turn 6: you use an item
turn 6, you: plays Desk Flip on Tea Sprout
turn 6, you: plays Counterweight
turn 6, you: uses a resource
turn 6, you: attacks with Overclocked Mill Worker, Leg Day Survivor
turn 6, Madame Darjeeling: attacks with Tea Sprout
turn 6, you: Overclocked Mill Worker blocks Tea Sprout
turn 7 begins: you 8 HP, Madame Darjeeling 24 HP; her side: Tea Sprout 3/3, Tea Sprout 1/1; your side: Leg Day Survivor 6/2
turn 7, you: plays Portal Ripper on Tea Sprout
turn 7, you: plays Counterweight
turn 7, you: attacks with Leg Day Survivor, Portal Ripper
turn 7, Madame Darjeeling: attacks with Tea Sprout, Tea Sprout
turn 8 begins: you 5 HP, Madame Darjeeling 14 HP; her side: Tea Sprout 3/3, Tea Sprout 1/1; your side: Leg Day Survivor 6/2, Portal Ripper 4/2
turn 8, you: plays Desk Flip on Tea Sprout
turn 8, you: uses a resource
turn 8, you: uses a resource
turn 8, you: attacks with Leg Day Survivor, Portal Ripper
turn 8, Madame Darjeeling: attacks with Tea Sprout
turn 9 begins: you 2 HP, Madame Darjeeling 2 HP; her side: Tea Sprout 3/3, Tea Sprout 1/1; your side: Leg Day Survivor 6/2, Portal Ripper 4/2
turn 9, you: plays Kettlebell
turn 9, you: uses Kettlebell
turn 9, you: uses a resource
turn 9, you: attacks with Leg Day Survivor, Portal Ripper
result: WIN (turn 9, your HP 2, Madame Darjeeling HP -9)
```

## 2. Behind the Velvet Rope (Maurice, Head of Security)

*Twenty-four bouncers in six turns, a cover charge every turn, and Maurice drinks for free.*  Octavia's hint: "Twenty-four bouncers and one velvet rope. Nobody gets past them one at a time, darling. All at once, though..."

**HP 40.** House rules:

- **The House Plays No Cards** (hers): Maurice's deck is all Infrastructure: no card is ever played from it. Everything that happens is on this list, the same way, in the same order, every time you sit down.
- **Doors Open** (hers): For his first six turns, four 4/4 Velvet Bouncers take their places each turn (Wallflower, Swat and Sucker Punch: they block, flyers too, hit first, and never attack).
- **Nobody Gets Past** (hers): Maurice's bouncers block every attacker they can, every time.
- **Cover Charge** (hers): At the start of each of his turns you pay the cover: you take 2 damage.
- **Comped Drinks** (hers): At the start of each of his turns Maurice gains 2 HP.
- **Last Call** (timed, shown from the start): On his turn 6, once that turn's bouncers are in, the doors close: no more Velvet Bouncers arrive after it.

**The weakness:** a wall of 1/4 blockers: a board wipe (4 damage to every unit, or destroy them all) clears the lot.

**Simulated** (`docs/design/sim/nov26n/puzzles_final_deckpuzzle_velvet_rope.md`, 12 games a deck (table 2: 8), seeds 8100+; the sim's player is the planning AI at Elite skill with its level's gear, or the gear listed):

| Puzzle | Deck | Kind | L | Won | Turns (wins) | HP left (wins) | Foe HP left (losses) |
|---|---|---|---:|---:|---:|---:|---:|
| Behind the Velvet Rope | Exploit: Bomb Squad (Beefcake) | exploit | 16 | **8/8** | 10.3 | 6.1 | - |
| Behind the Velvet Rope | Exploit: The Layoff (Necrocrat) | exploit | 16 | **2/8** | 12.5 | 3.5 | 30.5 |
| Behind the Velvet Rope | Exploit: Velvet Gloves (Elusive scouts + Beefcake tools) | exploit | 16 | **6/8** | 7.3 | 9.3 | 40.0 |
| Behind the Velvet Rope | Late: Beefcake Titans (L25) | late | 25 | **8/8** | 9.5 | 13.3 | - |
| Behind the Velvet Rope | Late: Necrocrat Board Control (L25) | late | 25 | **6/8** | 12.2 | 6.0 | 26.5 |
| Behind the Velvet Rope | Late: Gourmand Golem Kitchen (L25) | late | 25 | **8/8** | 12.0 | 13.3 | - |
| Behind the Velvet Rope | Late: Refusemancer Heap (L25) | late | 25 | **8/8** | 11.4 | 4.8 | - |
| Behind the Velvet Rope | Reference: Beefcake L16 | reference | 16 | **6/8** | 11.5 | 7.3 | 40.0 |
| Behind the Velvet Rope | Reference: Necrocrat L16 | reference | 16 | **0/8** | - | - | 39.9 |
| Behind the Velvet Rope | Reference: Gourmand L16 | reference | 16 | **6/8** | 12.5 | 8.3 | 35.5 |
| Behind the Velvet Rope | Reference: Refusemancer L16 | reference | 16 | **1/8** | 11.0 | 2.0 | 40.0 |

**The decks** (every list is 45+ cards within the copy caps of its level):

- **Exploit: Bomb Squad (Beefcake)** (L16): 2x B-38, 3x B-21, 3x B-34, 3x B-13, 3x B-12, 3x B-11, 3x B-26, 3x B-06, 3x B-07, 3x B-25, 2x B-35, 18x BAS-B.
- **Exploit: The Layoff (Necrocrat)** (L16): 2x N-29, 3x N-35, 3x N-02, 3x N-06, 3x N-26, 3x N-39, 2x N-23, 3x N-03, 3x N-07, 3x N-15, 2x N-34, 18x BAS-N.
- **Exploit: Velvet Gloves (Elusive scouts + Beefcake tools)** (L16): 3x C-23, 3x C-11, 3x C-26, 3x B-02, 3x B-16, 3x B-18, 3x B-14, 3x B-17, 3x B-21, 3x B-07, 18x BAS-B.
- **Late: Beefcake Titans (L25)** (L25): 3x B-28, 3x B-13, 3x B-38, 3x B-27, 3x B-29, 3x B-37, 3x B-11, 3x B-26, 3x B-25, 3x B-21, 2x B-32, 2x B-30, 3x B-34, 18x BAS-B. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Necrocrat Board Control (L25)** (L25): 3x N-29, 3x N-34, 3x N-15, 3x N-28, 3x N-23, 3x N-03, 3x N-07, 3x N-26, 3x N-06, 3x N-38, 3x N-35, 2x N-27, 2x N-32, 3x INF-02, 15x BAS-N. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Gourmand Golem Kitchen (L25)** (L25): 2x G-33, 3x G-28, 2x G-30, 1x G-32, 3x G-29, 3x G-27, 3x G-12, 3x G-22, 3x G-08, 3x G-25, 2x G-26, 3x G-20, 3x G-05, 16x BAS-G. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Refusemancer Heap (L25)** (L25): 2x R-33, 2x R-30, 2x R-29, 3x R-36, 3x R-28, 2x R-27, 3x R-35, 3x R-22, 3x R-25, 3x R-09, 3x R-07, 3x R-05, 16x BAS-R. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Reference decks**: each Path's `ProgressionModel.reference_deck` at L16 with `equipment_for` / `items_for` of that level.

**A recorded winning line** (Exploit: Bomb Squad (Beefcake), the player's shuffle seed 8100, won on turn 9; the test replays it):

```
turn 0 begins: you 18 HP, Maurice, Head of Security 40 HP; her side: nothing; your side: nothing
turn 1 begins: you 18 HP, Maurice, Head of Security 40 HP; her side: nothing; your side: nothing
turn 2 begins: you 16 HP, Maurice, Head of Security 40 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: nothing
turn 2, you: plays Late-ish Courier
turn 3 begins: you 14 HP, Maurice, Head of Security 40 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: Late-ish Courier 5/2
turn 3: you use an item
turn 3, you: plays Portal Ripper on Velvet Bouncer
turn 4 begins: you 16 HP, Maurice, Head of Security 40 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: Late-ish Courier 5/2, Portal Ripper 5/3
turn 4, you: plays The Carpool
turn 5 begins: you 14 HP, Maurice, Head of Security 40 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: Late-ish Courier 5/2, Portal Ripper 5/3, The Carpool 6/4
turn 5, you: plays The Carpool
turn 6 begins: you 12 HP, Maurice, Head of Security 40 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: Late-ish Courier 5/2, Portal Ripper 5/3, The Carpool 6/4, The Carpool 6/4
turn 6, you: plays Bomb in the Pack
turn 6, you: attacks with Late-ish Courier, Portal Ripper, The Carpool, The Carpool
turn 6: a scripted moment fires (1 so far)
turn 7 begins: you 10 HP, Maurice, Head of Security 20 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: Late-ish Courier 5/2, Portal Ripper 5/3, The Carpool 6/4, The Carpool 6/4
turn 7, you: uses a resource
turn 7, you: uses a resource
turn 7, you: plays Flex on 'Em
turn 7, you: attacks with The Carpool, The Carpool
turn 7, Maurice, Head of Security: Velvet Bouncer blocks The Carpool, Velvet Bouncer blocks The Carpool
turn 8 begins: you 8 HP, Maurice, Head of Security 18 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: Late-ish Courier 5/2, Portal Ripper 5/3, The Carpool 6/4, The Carpool 6/4
turn 8, you: plays Beefy Bouncer
turn 9 begins: you 6 HP, Maurice, Head of Security 20 HP; her side: Velvet Bouncer 4/4, Velvet Bouncer 4/4; your side: Late-ish Courier 5/2, Portal Ripper 5/3, The Carpool 6/4, The Carpool 6/4, Beefy Bouncer 8/5
turn 9, you: plays Portal Ripper on Velvet Bouncer
turn 9, you: uses a resource
turn 9, you: uses a resource
turn 9, you: attacks with Late-ish Courier, Portal Ripper, The Carpool, The Carpool, Beefy Bouncer, Portal Ripper
turn 9, Maurice, Head of Security: Velvet Bouncer blocks Beefy Bouncer
result: WIN (turn 9, your HP 6, Maurice, Head of Security HP -13)
```

## 3. The Last Ride (Dizzy Lizzie, Carousel Queen)

*A wall of painted ponies, a pony more every turn, and the ride ends on her seventh turn - whoever is still standing.*  Octavia's hint: "My ponies are lovely, sweetheart, but they never leave the ground. Mind the clock: the music always stops."

**HP 22.** House rules:

- **The House Plays No Cards** (hers): Dizzy Lizzie's deck is all Infrastructure: no card is ever played from it. Everything that happens is on this list, the same way, in the same order, every time you sit down.
- **All Aboard** (hers): She starts with four 0/6 Painted Ponies (Wallflower: they block, they never attack).
- **Round and Round** (hers): Two more 0/6 Painted Ponies join the carousel at the start of each of her turns.
- **Hold the Reins** (hers): Her ponies block every attacker they can, every time.
- **The Ride Ends** (timed, shown from the start): At the start of her 7th turn the music stops for good: if Lizzie is still standing, you lose the bout.

**The weakness:** a clock and a ground wall: damage that is never blocked (Flying, Elusive, damage straight to her) wins before her turn 7.

**Simulated** (`docs/design/sim/nov26n/puzzles_final_deckpuzzle_last_ride.md`, 12 games a deck (table 2: 8), seeds 8100+; the sim's player is the planning AI at Elite skill with its level's gear, or the gear listed):

| Puzzle | Deck | Kind | L | Won | Turns (wins) | HP left (wins) | Foe HP left (losses) |
|---|---|---|---:|---:|---:|---:|---:|
| The Last Ride | Exploit: Flying Circus (Necrocrat flyers) | exploit | 18 | **11/12** | 5.9 | 19.0 | 7.0 |
| The Last Ride | Exploit: Burn Notice (Beefcake burn to face) | exploit | 18 | **1/12** | 6.0 | 19.0 | 17.5 |
| The Last Ride | Exploit: Ghost Kitchen (Gourmand-Necrocrat flyers) | exploit | 18 | **12/12** | 5.3 | 19.0 | - |
| The Last Ride | Late: Beefcake Titans (L25) | late | 25 | **8/12** | 6.8 | 11.0 | 6.5 |
| The Last Ride | Late: Necrocrat Board Control (L25) | late | 25 | **10/12** | 6.9 | 11.0 | 15.0 |
| The Last Ride | Late: Gourmand Golem Kitchen (L25) | late | 25 | **0/12** | - | - | 21.3 |
| The Last Ride | Late: Refusemancer Heap (L25) | late | 25 | **0/12** | - | - | 19.6 |
| The Last Ride | Reference: Beefcake L18 | reference | 18 | **1/12** | 7.0 | 19.0 | 20.8 |
| The Last Ride | Reference: Necrocrat L18 | reference | 18 | **1/12** | 6.0 | 19.0 | 13.7 |
| The Last Ride | Reference: Gourmand L18 | reference | 18 | **0/12** | - | - | 20.3 |
| The Last Ride | Reference: Refusemancer L18 | reference | 18 | **0/12** | - | - | 18.0 |

**The decks** (every list is 45+ cards within the copy caps of its level):

- **Exploit: Flying Circus (Necrocrat flyers)** (L18): 3x N-06, 3x N-26, 3x N-39, 3x C-04, 3x N-08, 3x C-11, 3x C-13, 3x N-02, 3x N-01, 3x N-37, 18x BAS-N.
- **Exploit: Burn Notice (Beefcake burn to face)** (L18): 3x B-21, 3x B-34, 3x B-25, 3x B-13, 3x B-12, 3x B-26, 3x B-06, 3x B-10, 3x B-35, 3x B-17, 18x BAS-B.
- **Exploit: Ghost Kitchen (Gourmand-Necrocrat flyers)** (L18): 2x GN-07, 3x GN-04, 2x GN-12, 3x G-01, 3x G-25, 3x N-06, 3x N-26, 3x N-39, 3x G-34, 3x GN-01, 9x BAS-G, 9x BAS-N.
- **Late: Beefcake Titans (L25)** (L25): 3x B-28, 3x B-13, 3x B-38, 3x B-27, 3x B-29, 3x B-37, 3x B-11, 3x B-26, 3x B-25, 3x B-21, 2x B-32, 2x B-30, 3x B-34, 18x BAS-B.
- **Late: Necrocrat Board Control (L25)** (L25): 3x N-29, 3x N-34, 3x N-15, 3x N-28, 3x N-23, 3x N-03, 3x N-07, 3x N-26, 3x N-06, 3x N-38, 3x N-35, 2x N-27, 2x N-32, 3x INF-02, 15x BAS-N.
- **Late: Gourmand Golem Kitchen (L25)** (L25): 2x G-33, 3x G-28, 2x G-30, 1x G-32, 3x G-29, 3x G-27, 3x G-12, 3x G-22, 3x G-08, 3x G-25, 2x G-26, 3x G-20, 3x G-05, 16x BAS-G. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Refusemancer Heap (L25)** (L25): 2x R-33, 2x R-30, 2x R-29, 3x R-36, 3x R-28, 2x R-27, 3x R-35, 3x R-22, 3x R-25, 3x R-09, 3x R-07, 3x R-05, 16x BAS-R. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Reference decks**: each Path's `ProgressionModel.reference_deck` at L18 with `equipment_for` / `items_for` of that level.

**A recorded winning line** (Exploit: Flying Circus (Necrocrat flyers), the player's shuffle seed 8100, won on turn 7; the test replays it):

```
turn 0 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 22 HP; her side: nothing; your side: nothing
turn 1 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 22 HP; her side: Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6; your side: nothing
turn 2 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 22 HP; her side: Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6; your side: nothing
turn 2, you: plays Infernal Intern
turn 3 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 22 HP; her side: Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6; your side: Infernal Intern 5/3
turn 3, you: plays Infernal Intern
turn 3, you: attacks with Infernal Intern
turn 3, Dizzy Lizzie, Carousel Queen: Painted Pony blocks Infernal Intern
turn 3: you use an item
turn 4 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 22 HP; her side: Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6; your side: Infernal Intern 5/3, Infernal Intern 5/3
turn 4, you: plays Soul Collector
turn 4, you: attacks with Infernal Intern, Infernal Intern
turn 4, Dizzy Lizzie, Carousel Queen: Painted Pony blocks Infernal Intern, Painted Pony blocks Infernal Intern
turn 5 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 20 HP; her side: Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6; your side: Infernal Intern 5/3, Infernal Intern 5/3, Soul Collector 5/4
turn 5, you: plays Audit Wraith
turn 5, you: plays Traveler's Sword
turn 5, you: uses Traveler's Sword
turn 5, you: attacks with Infernal Intern, Infernal Intern, Soul Collector
turn 5, Dizzy Lizzie, Carousel Queen: Painted Pony blocks Infernal Intern, Painted Pony blocks Infernal Intern
turn 6 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 15 HP; her side: Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6; your side: Infernal Intern 7/3, Infernal Intern 5/3, Soul Collector 5/4, Audit Wraith 5/3
turn 6, you: plays Traveler's Sword
turn 6, you: plays Courier Pigeon
turn 6, you: uses Traveler's Sword
turn 6, you: attacks with Infernal Intern, Infernal Intern, Soul Collector, Audit Wraith
turn 6, Dizzy Lizzie, Carousel Queen: Painted Pony blocks Infernal Intern, Painted Pony blocks Infernal Intern
turn 7 begins: you 19 HP, Dizzy Lizzie, Carousel Queen 3 HP; her side: Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6, Painted Pony 0/6; your side: Infernal Intern 7/3, Infernal Intern 5/3, Soul Collector 7/4, Audit Wraith 5/3, Courier Pigeon 4/2
turn 7, you: uses Traveler's Sword
turn 7, you: plays Corporate-Approved Pen
turn 7, you: uses Corporate-Approved Pen
turn 7, you: attacks with Infernal Intern, Infernal Intern, Soul Collector, Audit Wraith, Courier Pigeon
turn 7, Dizzy Lizzie, Carousel Queen: Painted Pony blocks Infernal Intern, Painted Pony blocks Infernal Intern
result: WIN (turn 7, your HP 19, Dizzy Lizzie, Carousel Queen HP -15)
```

## 4. The Confetti Cannon (Tilda Tinsel, Confetti Cannoneer)

*Two critters a turn, a cannon that pops every unit on the table, and a crowd that cheers every time one of hers falls.*  Octavia's hint: "The crowd adores a tragic exit, darling, and they're not fussy about whose. Count the curtain calls."

**HP 38.** House rules:

- **The House Plays No Cards** (hers): Tilda Tinsel's deck is all Infrastructure: no card is ever played from it. Everything that happens is on this list, the same way, in the same order, every time you sit down.
- **Fire the Cannon!** (hers): At the start of each of her turns the cannon goes off: 1 damage to every unit on the table, hers and yours.
- **Encore!** (hers): Then two 1/1 Confetti Critters land on her side, each of her turns.
- **Into the Breach** (hers): Her critters throw themselves in front of every attacker they can, every time.
- **Showstopper** (hers): Whenever one of HER units dies, you lose 2 HP.
- **Showstopper (Both Ways)** (yours): Whenever one of YOUR units dies, Tilda loses 2 HP. The crowd isn't fussy.

**The weakness:** a rule that cuts both ways: the cannon kills your small units too, and every unit of yours that dies costs HER 2 HP.

**Simulated** (`docs/design/sim/nov26n/puzzles_final_deckpuzzle_confetti.md`, 12 games a deck (table 2: 8), seeds 8100+; the sim's player is the planning AI at Elite skill with its level's gear, or the gear listed):

| Puzzle | Deck | Kind | L | Won | Turns (wins) | HP left (wins) | Foe HP left (losses) |
|---|---|---|---:|---:|---:|---:|---:|
| The Confetti Cannon | Exploit: Rat Parade (Refusemancer tokens) | exploit | 20 | **11/12** | 6.1 | 4.0 | 15.0 |
| The Confetti Cannon | Exploit: Temp Agency (Necrocrat sacrifice) | exploit | 20 | **7/12** | 5.4 | 7.1 | 14.6 |
| The Confetti Cannon | Exploit: Militia Muster (Pathless tokens) | exploit | 20 | **5/12** | 6.0 | 4.0 | 9.1 |
| The Confetti Cannon | Late: Beefcake Titans (L25) | late | 25 | **11/12** | 7.2 | 6.2 | -1.0 |
| The Confetti Cannon | Late: Necrocrat Board Control (L25) | late | 25 | **6/12** | 8.0 | 3.7 | 11.7 |
| The Confetti Cannon | Late: Gourmand Golem Kitchen (L25) | late | 25 | **10/12** | 7.4 | 4.8 | 20.0 |
| The Confetti Cannon | Late: Refusemancer Heap (L25) | late | 25 | **2/12** | 7.5 | 3.0 | 14.5 |
| The Confetti Cannon | Reference: Beefcake L20 | reference | 20 | **3/12** | 7.3 | 2.7 | 16.2 |
| The Confetti Cannon | Reference: Necrocrat L20 | reference | 20 | **6/12** | 7.0 | 3.0 | 19.3 |
| The Confetti Cannon | Reference: Gourmand L20 | reference | 20 | **7/12** | 6.7 | 4.9 | 15.8 |
| The Confetti Cannon | Reference: Refusemancer L20 | reference | 20 | **4/12** | 6.0 | 3.5 | 23.3 |

**The decks** (every list is 45+ cards within the copy caps of its level):

- **Exploit: Rat Parade (Refusemancer tokens)** (L20): 3x R-35, 3x R-05, 3x R-06, 3x R-23, 3x R-02, 3x R-01, 3x R-37, 3x R-34, 3x R-07, 3x R-09, 18x BAS-R.
- **Exploit: Temp Agency (Necrocrat sacrifice)** (L20): 3x N-35, 2x N-14, 3x N-20, 3x N-21, 3x N-01, 3x N-02, 3x N-04, 3x N-38, 3x N-23, 3x N-07, 18x BAS-N.
- **Exploit: Militia Muster (Pathless tokens)** (L20): 3x C-22, 3x C-17, 3x C-01, 3x C-04, 3x C-02, 3x C-03, 3x C-05, 3x C-08, 3x C-14, 3x C-13, 18x BAS-B.
- **Late: Beefcake Titans (L25)** (L25): 3x B-28, 3x B-13, 3x B-38, 3x B-27, 3x B-29, 3x B-37, 3x B-11, 3x B-26, 3x B-25, 3x B-21, 2x B-32, 2x B-30, 3x B-34, 18x BAS-B. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Necrocrat Board Control (L25)** (L25): 3x N-29, 3x N-34, 3x N-15, 3x N-28, 3x N-23, 3x N-03, 3x N-07, 3x N-26, 3x N-06, 3x N-38, 3x N-35, 2x N-27, 2x N-32, 3x INF-02, 15x BAS-N. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Gourmand Golem Kitchen (L25)** (L25): 2x G-33, 3x G-28, 2x G-30, 1x G-32, 3x G-29, 3x G-27, 3x G-12, 3x G-22, 3x G-08, 3x G-25, 2x G-26, 3x G-20, 3x G-05, 16x BAS-G. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Refusemancer Heap (L25)** (L25): 2x R-33, 2x R-30, 2x R-29, 3x R-36, 3x R-28, 2x R-27, 3x R-35, 3x R-22, 3x R-25, 3x R-09, 3x R-07, 3x R-05, 16x BAS-R. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Reference decks**: each Path's `ProgressionModel.reference_deck` at L20 with `equipment_for` / `items_for` of that level.

**A recorded winning line** (Exploit: Rat Parade (Refusemancer tokens), the player's shuffle seed 8100, won on turn 7; the test replays it):

```
turn 0 begins: you 20 HP, Tilda Tinsel, Confetti Cannoneer 38 HP; her side: nothing; your side: nothing
turn 1 begins: you 20 HP, Tilda Tinsel, Confetti Cannoneer 38 HP; her side: nothing; your side: nothing
turn 1, you: plays Curbside Rat
turn 2 begins: you 20 HP, Tilda Tinsel, Confetti Cannoneer 38 HP; her side: Confetti Critter 1/1, Confetti Critter 1/1; your side: Curbside Rat 4/3
turn 2: you use an item
turn 2: you use an item
turn 2, you: plays Dumpster Diver
turn 2, you: attacks with Curbside Rat
turn 2, Tilda Tinsel, Confetti Cannoneer: Confetti Critter blocks Curbside Rat
turn 2: you use an item
turn 3 begins: you 20 HP, Tilda Tinsel, Confetti Cannoneer 38 HP; her side: Confetti Critter 1/1, Confetti Critter 1/1; your side: Curbside Rat 4/3, Dumpster Diver 4/3
turn 3, you: plays Mulch Mole
turn 3, you: attacks with Curbside Rat, Dumpster Diver
turn 3, Tilda Tinsel, Confetti Cannoneer: Confetti Critter blocks Curbside Rat, Confetti Critter blocks Dumpster Diver
turn 4 begins: you 16 HP, Tilda Tinsel, Confetti Cannoneer 38 HP; her side: Confetti Critter 1/1, Confetti Critter 1/1; your side: Curbside Rat 4/3, Dumpster Diver 4/3, Mulch Mole 3/3
turn 4, you: uses Mulch Mole
turn 4, you: plays Heap Tortoise
turn 4, you: attacks with Curbside Rat, Dumpster Diver
turn 4, Tilda Tinsel, Confetti Cannoneer: Confetti Critter blocks Curbside Rat, Confetti Critter blocks Dumpster Diver
turn 5 begins: you 12 HP, Tilda Tinsel, Confetti Cannoneer 38 HP; her side: Confetti Critter 1/1, Confetti Critter 1/1; your side: Curbside Rat 4/3, Dumpster Diver 4/3, Mulch Mole 3/3, Heap Tortoise 8/7
turn 5, you: plays Kidding Around
turn 5, you: plays Mulch Mole
turn 5, you: attacks with Heap Tortoise, Curbside Rat, Dumpster Diver
turn 5, Tilda Tinsel, Confetti Cannoneer: Confetti Critter blocks Heap Tortoise, Confetti Critter blocks Curbside Rat
turn 6 begins: you 8 HP, Tilda Tinsel, Confetti Cannoneer 34 HP; her side: Confetti Critter 1/1, Confetti Critter 1/1; your side: Curbside Rat 4/3, Dumpster Diver 4/3, Mulch Mole 3/3, Heap Tortoise 8/7, Kidding Around 5/4, Goat 4/2, Mulch Mole 3/3
turn 6, you: plays Bird of Paradump
turn 6, you: attacks with Heap Tortoise, Kidding Around, Curbside Rat, Dumpster Diver, Goat, Mulch Mole
turn 6, Tilda Tinsel, Confetti Cannoneer: Confetti Critter blocks Heap Tortoise, Confetti Critter blocks Kidding Around
turn 6, you: uses Mulch Mole
turn 6, you: uses Mulch Mole
turn 7 begins: you 6 HP, Tilda Tinsel, Confetti Cannoneer 19 HP; her side: Confetti Critter 1/1, Confetti Critter 1/1; your side: Curbside Rat 4/3, Dumpster Diver 4/3, Mulch Mole 3/3, Heap Tortoise 8/7, Kidding Around 5/4, Goat 4/2, Mulch Mole 3/3, Bird of Paradump 3/2
turn 7, you: attacks with Curbside Rat, Dumpster Diver, Mulch Mole, Heap Tortoise, Kidding Around, Goat, Mulch Mole, Bird of Paradump
turn 7, Tilda Tinsel, Confetti Cannoneer: Confetti Critter blocks Heap Tortoise, Confetti Critter blocks Kidding Around
result: WIN (turn 7, your HP 2, Tilda Tinsel, Confetti Cannoneer HP -2)
```

## 5. All In ("Honest" Hal Lowball)

*One of your cards off the table every turn, a pit boss every other turn, and forty-four HP. The house always collects.*  Octavia's hint: "Hal takes one thing off your table every turn, darling. One. So don't bring him one thing. And he never, ever touches the furniture."

**HP 44.** House rules:

- **The House Plays No Cards** (hers): Hal's deck is all Infrastructure: no card is ever played from it. Everything that happens is on this list, the same way, in the same order, every time you sit down.
- **The House Collects** (hers): At the start of each of his turns Hal takes one of your cards in play off the table and destroys it: a unit, a Tool, a Wonder or a set trap, never Infrastructure. It looks random and is not. He counts your cards in the order they came into play, and the house's fixed shuffle names one place in that count for each turn: the same turn with the same number of cards always loses the same place.
- **The Pit Boss** (hers): Then, on every second turn of his (his 2nd, 4th, 6th...), a 3/4 Pit Boss with Bulldoze joins him.

**The weakness:** he removes exactly one card a turn: go wide with cheap bodies and tokens (each loss is a 1/1), lean on the Infrastructure he cannot touch, bring things back from the Refuse Pile, or end it before the Pit Bosses pile up.

**Simulated** (`docs/design/sim/nov26n/puzzles_final_deckpuzzle_all_in.md`, 12 games a deck (table 2: 8), seeds 8100+; the sim's player is the planning AI at Elite skill with its level's gear, or the gear listed):

| Puzzle | Deck | Kind | L | Won | Turns (wins) | HP left (wins) | Foe HP left (losses) |
|---|---|---|---:|---:|---:|---:|---:|
| All In | Exploit: Full Table (Refusemancer-Necrocrat swarm) | exploit | 23 | **9/12** | 8.7 | 13.7 | 26.7 |
| All In | Exploit: Mercenary Company (Pathless tokens) | exploit | 23 | **7/12** | 11.1 | 15.6 | 29.2 |
| All In | Exploit: Rat Parade (Refusemancer tokens) | exploit | 23 | **7/12** | 9.6 | 13.7 | 22.8 |
| All In | Late: Beefcake Titans (L25) | late | 25 | **4/12** | 13.0 | 13.5 | 14.5 |
| All In | Late: Necrocrat Board Control (L25) | late | 25 | **12/12** | 12.8 | 21.3 | - |
| All In | Late: Gourmand Golem Kitchen (L25) | late | 25 | **10/12** | 15.4 | 17.6 | 42.0 |
| All In | Late: Refusemancer Heap (L25) | late | 25 | **5/12** | 11.2 | 15.0 | 24.3 |
| All In | Reference: Beefcake L23 | reference | 23 | **1/12** | 11.0 | 8.0 | 32.2 |
| All In | Reference: Necrocrat L23 | reference | 23 | **4/12** | 10.8 | 4.5 | 38.8 |
| All In | Reference: Gourmand L23 | reference | 23 | **6/12** | 10.7 | 5.3 | 36.7 |
| All In | Reference: Refusemancer L23 | reference | 23 | **2/12** | 11.0 | 7.0 | 43.4 |

**The decks** (every list is 45+ cards within the copy caps of its level):

- **Exploit: Full Table (Refusemancer-Necrocrat swarm)** (L23): 3x R-35, 3x NR-01, 3x NR-09, 3x NR-06, 3x R-05, 3x N-35, 3x R-06, 3x N-02, 3x R-23, 3x N-01, 9x BAS-R, 9x BAS-N. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Exploit: Mercenary Company (Pathless tokens)** (L23): 3x C-22, 3x C-17, 3x N-35, 3x C-05, 3x C-08, 3x C-09, 3x C-03, 3x N-23, 3x N-04, 3x N-07, 18x BAS-N. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Exploit: Rat Parade (Refusemancer tokens)** (L23): 3x R-35, 3x R-05, 3x R-06, 3x R-23, 3x R-02, 3x R-01, 3x R-37, 3x R-34, 3x R-07, 3x R-09, 18x BAS-R. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Beefcake Titans (L25)** (L25): 3x B-28, 3x B-13, 3x B-38, 3x B-27, 3x B-29, 3x B-37, 3x B-11, 3x B-26, 3x B-25, 3x B-21, 2x B-32, 2x B-30, 3x B-34, 18x BAS-B. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Necrocrat Board Control (L25)** (L25): 3x N-29, 3x N-34, 3x N-15, 3x N-28, 3x N-23, 3x N-03, 3x N-07, 3x N-26, 3x N-06, 3x N-38, 3x N-35, 2x N-27, 2x N-32, 3x INF-02, 15x BAS-N. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Gourmand Golem Kitchen (L25)** (L25): 2x G-33, 3x G-28, 2x G-30, 1x G-32, 3x G-29, 3x G-27, 3x G-12, 3x G-22, 3x G-08, 3x G-25, 2x G-26, 3x G-20, 3x G-05, 16x BAS-G. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Late: Refusemancer Heap (L25)** (L25): 2x R-33, 2x R-30, 2x R-29, 3x R-36, 3x R-28, 2x R-27, 3x R-35, 3x R-22, 3x R-25, 3x R-09, 3x R-07, 3x R-05, 16x BAS-R. Gear: saucepan_helmet, cardboard_cuirass, glass_jaw_gauntlets, dog_eared_bookmark, travelers_boots.
- **Reference decks**: each Path's `ProgressionModel.reference_deck` at L23 with `equipment_for` / `items_for` of that level.

**A recorded winning line** (Exploit: Full Table (Refusemancer-Necrocrat swarm), the player's shuffle seed 8101, won on turn 7; the test replays it):

```
turn 0 begins: you 23 HP, "Honest" Hal Lowball 44 HP; her side: nothing; your side: nothing
turn 1 begins: you 23 HP, "Honest" Hal Lowball 44 HP; her side: nothing; your side: nothing
turn 1, you: plays Curbside Rat
turn 2 begins: you 23 HP, "Honest" Hal Lowball 44 HP; her side: nothing; your side: nothing
turn 2, you: plays Sewer Rat Courier
turn 2, "Honest" Hal Lowball: uses a resource
turn 3 begins: you 23 HP, "Honest" Hal Lowball 44 HP; her side: Pit Boss 3/4; your side: Rat 1/1
turn 3: you use an item
turn 3, you: plays Kidding Around
turn 3, "Honest" Hal Lowball: uses a resource
turn 3, "Honest" Hal Lowball: uses a resource
turn 3, "Honest" Hal Lowball: attacks with Pit Boss
turn 4 begins: you 20 HP, "Honest" Hal Lowball 44 HP; her side: Pit Boss 3/4; your side: Kidding Around 2/3, Goat 1/1
turn 4, you: plays Sewer Choir
turn 4, you: uses a resource
turn 4, you: attacks with Kidding Around, Goat
turn 4, "Honest" Hal Lowball: uses a resource
turn 5 begins: you 20 HP, "Honest" Hal Lowball 41 HP; her side: Pit Boss 3/4, Pit Boss 3/4; your side: Kidding Around 2/3, Sewer Choir 3/1, Rat 3/1, Rat 3/1
turn 5, you: plays Sewer Choir
turn 5, you: plays Sewer Rat Courier
turn 5, "Honest" Hal Lowball: uses a resource
turn 5, "Honest" Hal Lowball: attacks with Pit Boss, Pit Boss
turn 6 begins: you 14 HP, "Honest" Hal Lowball 41 HP; her side: Pit Boss 3/4, Pit Boss 3/4; your side: Sewer Choir 3/1, Rat 3/1, Rat 3/1, Sewer Choir 3/1, Rat 3/1, Rat 3/1, Sewer Rat Courier 2/1, Rat 3/1
turn 6: you use an item
turn 6, you: plays Plague of Rats
turn 6, you: uses a resource
turn 6, you: attacks with Sewer Choir, Rat, Rat, Sewer Choir, Rat, Rat, Sewer Rat Courier, Rat
turn 6, "Honest" Hal Lowball: uses a resource
turn 6, "Honest" Hal Lowball: attacks with Pit Boss, Pit Boss
turn 7 begins: you 14 HP, "Honest" Hal Lowball 18 HP; her side: Pit Boss 3/4, Pit Boss 3/4, Pit Boss 3/4; your side: Sewer Choir 3/1, Rat 3/1, Rat 3/1, Sewer Choir 3/1, Rat 3/1, Rat 3/1, Sewer Rat Courier 4/1, Rat 3/1, Rat 1/1, Rat 3/1
turn 7, you: plays Sewer Rat Courier
turn 7, you: uses a resource
turn 7, you: plays Rat Swarm
turn 7, you: attacks with Sewer Choir, Rat, Rat, Sewer Choir, Rat, Rat, Sewer Rat Courier, Rat, Rat, Rat
result: WIN (turn 7, your HP 14, "Honest" Hal Lowball HP -11)
```

