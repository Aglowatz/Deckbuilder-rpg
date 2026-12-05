# The trap tuning pass (Dec 5)

Brief: `docs/prompts/fable_dec05_day.md`, Part A. **The owner's rule:** a trap can be played around, so it does noticeably more
than a spell of its cost, and a 4-cost trap essentially kills a unit when it springs. Rough scale for damage traps: cost 1 to 2
about 3 to 4 damage, cost 3 about 4 to 5, cost 4 or more about 6 or "destroy", adjusted for any rider.

**In short.** The game has 42 traps. **30 were tuned up** (more damage, a bigger effect, a second effect, or a lower cost) and
**12 were left** because they already beat a spell of their cost. Nothing was made weaker. The Pathless traps were moved the
least, since every deck can run them. Two trap boots were added (below). The card sheet's CSV, the card scripts, the card
files and the audit's expectations all carry the new numbers; **your Google Sheet does not**: the cells are listed at the end.

How to apply it again from the sheet's old state: `python tools/card_audit/card_changes_dec05.py`, then
`bash tools/import_cards.sh --stamp` and `--write`, then `python tools/card_audit/expected_dec05.py`.

## What a spell does for the same cost (the yardstick)

| Cost | Spells in the game |
|---:|---|
| 1 | Dropped Weights: 2 damage to a unit |
| 2 | Let Them Eat Cake: 3 damage; Desk Flip: 2 damage (4 to a Necrocrat unit) |
| 3 | Pink Slip: destroy a unit with attack 3 or less; Plate It: Plate a unit; Final Notice: destroy a unit and create a Red Tape; Pest Control: send a unit back; Membership Cancellation: destroy a Tool or Wonder |
| 4 | To Die For: destroy a unit and create two Ingredients; Decomposition Notice: destroy a unit and create Garbage; Protein Farts: 4 damage to all units |
| 5 | Bomb in the Pack: 4 damage to each enemy unit; Demolition Permit: destroy a unit and three resources |

A spell does this at once, to the target you choose. A trap waits for the opponent to walk into it, hits what the opponent
chose to expose, and can be dodged. So each trap below does more than its row here.

## Every trap changed (30)

Cost is written as on the card, with the total in brackets.

| Card | Paths | Cost | Text | Why |
|---|---|---|---|---|
| Reclaimed Land (`R-13`) | R | 2(R) (3) -> **1(R) (2)** | When an Infrastructure enters under your opponent's control, search your deck for an Infrastructure and put it onto the field. (unchanged) | one Infrastructure for 3 was a spell's rate |
| Rusty Spring Trap (`R-14`) | R | 1(R) (2) | When an opposing unit attacks, deal 2 damage to it. -> **When an opposing unit attacks, deal 4 damage to it.** | a 2-cost spell deals 3 |
| Turf War (`R-15`) | R | 1(R) (2) | When an opposing unit attacks, the unit you control with the highest attack brawls it. -> **When an opposing unit attacks, the unit you control with the highest attack gets +1/+1 until the end of the enemy's turn, then brawls it.** | it needs a unit of yours and often traded evenly |
| Recycling Day (`R-16`) | R | 2(R) (3) -> **1(R) (2)** | When your opponent plays a Tool or Wonder, destroy it and create a Garbage. -> **When your opponent plays a Tool or Wonder, destroy it and create two Garbage.** | narrow: the 3-cost spell destroys any Tool or Wonder on the table |
| Second-Hand Life (`R-24`) | R | 1(R) (2) | When a unit you control dies, return it to your hand and create a Garbage. -> **When a unit you control dies, return it to your hand and create two Garbage.** | Permission to Die - Denied puts the unit back on the table for the same cost |
| Bulk Trash Day (`R-31`) | R | 3(R)(R) (5) -> **1(R)(R) (3)** | When your opponent plays a Tool or Wonder, destroy all Tools and Wonders your opponent controls. (unchanged) | an Epic that waits for the opponent to play a Tool or Wonder: 5 was never worth holding |
| Sent Back to the Kitchen (`G-17`) | G | 2(G) (3) -> **1(G) (2)** | When an opposing unit attacks, send it back to its owner's hand. -> **When an opposing unit attacks, send it back to its owner's hand and create an Ingredient.** | the 3-cost spell sends back any unit, at once |
| Health Code Violation (`G-24`) | G | 2(G) (3) | When an opposing unit enters, send it back to its owner's hand and create an Ingredient. -> **When an opposing unit enters, send it back to its owner's hand and create two Ingredients.** | the unit comes straight back next turn |
| Late Fee (`N-11`) | N | 1(N) (2) | When your opponent plays a card that costs 4 or more, they lose 2 HP. -> **When your opponent plays a card that costs 4 or more, they lose 3 HP and you create a Red Tape.** | 2 HP for a card that may never spring |
| Invisible Ink (`N-12`) | N | 1(N) (2) | When an opposing unit enters, exhaust it. It doesn't refresh during its controller's next turn. -> **When an opposing unit enters, exhaust it. It doesn't refresh during its controller's next turn. Create a Red Tape.** | a delay, not an answer: it comes with a Red Tape now |
| Service Charge (`N-36`) | N | 1(N) (2) | When your opponent plays their second card in a turn, they lose 2 HP and you create a Red Tape. -> **When your opponent plays their second card in a turn, they lose 3 HP and you create a Red Tape.** | in line with Late Fee |
| Expired Goods (`GR-05`) | GR | 1(G)(R) (3) -> **(G)(R) (2)** | When your opponent plays a Wonder, destroy it and create two Ingredients. -> **When your opponent plays a Tool or Wonder, destroy it and create two Ingredients.** | Wonders only, at 3: the narrowest trap in the game |
| Leftovers (`GR-06`) | GR | (G)(R) (2) | When a unit you control dies, create a Garbage and an Ingredient. -> **When a unit you control dies, create two Garbage and two Ingredients.** | two resources for a card and a dead unit |
| Today's Special (`GR-14`) | GR | 2(G)(R) (4) -> **1(G)(R) (3)** | When an opposing unit attacks, Plate it and create a Garbage. -> **When an opposing unit attacks, Plate it and create a Garbage and an Ingredient.** | an Epic at 4 that did little more than Dinner Is Served at 2 |
| Dead on Arrival (`GN-05`) | GN | 1(G)(N) (3) | When an opposing unit with defense 2 or less enters, destroy it and create an Ingredient. -> **When an opposing unit with defense 4 or less enters, destroy it and create an Ingredient.** | Garbage Pit destroys any unit for the same cost |
| Carb Load (`GB-04`) | GB | 1(G)(B) (3) | When an opposing unit attacks, units you control get +1/+2 until the end of the enemy's turn. Create an Ingredient. -> **When an opposing unit attacks, units you control get +2/+2 until the end of the enemy's turn. Create an Ingredient.** | your blockers should win the fight it starts |
| Rat Swarm (`NR-06`) | NR | 1(N)(R) (3) | When an opposing unit attacks, create three 1/1 Rat tokens. -> **When an opposing unit attacks, create four 1/1 Rat tokens.** | three 1/1 for 3 is a spell's rate |
| Littering Citation (`NR-07`) | NR | 1(N)(R) (3) -> **(N)(R) (2)** | When your opponent creates a token, they lose 1 HP and you create a Garbage. -> **When your opponent creates a token, they lose 3 HP and you create two Garbage.** | since Dec 3 it springs on unit tokens and Contracts only: rare, so it pays more |
| Ghostly Garbage (`NR-08`) | NR | 1(N)(R) (3) -> **(N)(R) (2)** | When an opposing unit dies, create a 1/1 Rat token and a Garbage. -> **When an opposing unit dies, create two 1/1 Rat tokens and a Garbage.** | a 1/1 and a Garbage for 3 |
| Death Grip (`NB-11`) | NB | 1(N)(B) (3) -> **(N)(B) (2)** | When a unit you control dies, your opponent loses HP equal to its attack. (unchanged) | it needs your own unit to die first |
| Wrestling Ring Ambush (`BR-07`) | BR | 1(B)(R) (3) | When an opposing unit attacks, the unit you control with the highest attack gets +2/+0 until the end of the enemy's turn, then brawls it. -> **When an opposing unit attacks, the unit you control with the highest attack gets +3/+3 until the end of the enemy's turn, then brawls it.** | your unit should survive the brawl it wins |
| Swole Revenge (`BR-08`) | BR | (B)(R) (2) | When a unit you control dies, put two buffs on target unit you control. -> **When a unit you control dies, put three buffs on target unit you control.** | it needs a death and a second unit |
| Trash Can Lid Slam (`BR-09`) | BR | 2(B)(R) (4) | When an opposing unit enters, deal 3 damage to it. -> **When an opposing unit enters, deal 6 damage to it.** | the owner's example: a 4-cost trap kills what it catches |
| Trash Avalanche (`BR-15`) | BR | 3(B)(R) (5) | When an opposing unit attacks, deal 4 damage to each attacking unit. -> **When an opposing unit attacks, deal 6 damage to each attacking unit.** | an Epic at 5: Bomb in the Pack deals 4 to every enemy unit at once, attacking or not |
| Greased Pig (`GRB-01`) | GRB | 1(G)(R)(B) (4) -> **(G)(R)(B) (3)** | When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn. Create an Ingredient, a Garbage, and an Iron. -> **When an opposing unit attacks, it gets -4/-0 until the end of the enemy's turn. Create an Ingredient, a Garbage, and an Iron.** | it kills nothing: it is a 3-cost card now |
| Death Cap (`GRN-02`) | GRN | 1(G)(R)(N) (4) | When an opposing unit enters, it gets -2/-2 permanently. -> **When an opposing unit enters, it gets -4/-4 permanently.** | a 4-cost trap kills what it catches |
| Recycled Remains (`GRN-06`) | GRN | 2(G)(R)(N) (5) -> **1(G)(R)(N) (4)** | When a unit you control dies, Reinstate it at the start of your next turn and create an Ingredient. -> **When a unit you control dies, Reinstate it at the start of your next turn with two buffs, and create an Ingredient.** | an Epic at 5 that did less than Permission to Die - Denied at 2 |
| Condemned Building (`NBR-01`) | NBR | 1(N)(B)(R) (4) -> **(N)(B)(R) (3)** | When your opponent plays a Tool or Wonder, destroy it. Create a Red Tape, an Iron, and a Garbage. (unchanged) | narrow, like Recycling Day |
| Tripwire (`C-16`) | C | 1 (1) | When an opposing unit attacks, it gets -2/-0 until the end of the enemy's turn. -> **When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn.** | a Red Tape does -2/-0 for 1 energy |
| Emergency Rations (`C-18`) | C | 1 (1) | When your HP drops to 5 or less, gain 4 HP. -> **When your HP drops to 5 or less, gain 5 HP.** | one more HP: still a cushion, not a second life |

## The traps left as they were (12)

| Card | Cost | Text | Why it stays |
|---|---|---|---|
| Garbage Pit (`R-12`) | 2(R) (3) | When a unit enters under your opponent's control, destroy it and create Garbage equal to its defense. | destroys any unit that enters, for 3, and pays Garbage: already the model for the others |
| Back From the Heap (`R-32`) | 2(R)(R) (4) | When your HP drops to 5 or less, shuffle your Refuse Pile into your deck, gain 5 HP, and create five Garbage. | Legendary; it saves you from a lethal hit (kept on Dec 3) |
| Dinner Is Served (`G-16`) | 1(G) (2) | When an opposing unit with attack 3 or less attacks, Plate it (it becomes a 1/1 Snack token). | tuned on Nov 24 already (the owner cut its cost and kept "attack 3 or less") |
| Counterweight (`B-19`) | 2(B) (3) | When an opposing unit attacks, deal 5 damage to it. | 5 damage for 3: already at the top of the scale |
| Permission to Die - Denied (`N-25`) | 1(N) (2) | When a unit you control dies, Reinstate it. | a full Reinstate for 2 |
| Food Fight (`GR-04`) | (G)(R) (2) | When an opposing unit attacks, create a 3/3 Compost Golem token. | a 3/3 blocker out of nowhere for 2 |
| Reclamation Order (`NR-13`) | 2(N)(N)(R) (5) | When an opposing unit attacks, destroy it. At the start of your next turn, Reinstate it under your control. | destroys the attacker and brings it back as yours |
| Food Coma (`GRB-05`) | 2(G)(R)(B) (5) | When an opposing unit attacks, exhaust all units your opponent controls. They don't refresh during their controller's next turn. | shuts the whole enemy board down for a turn and a half |
| Zombie Apocalypse Drill (`NBR-06`) | 2(N)(B)(R) (5) | When an opposing unit attacks, create three 1/1 Zombie Temp tokens and three 1/1 Rat tokens. | six bodies |
| Ambush Party (`C-17`) | 2 (2) | When an opposing unit attacks, create two 1/1 Militia tokens. | two blockers for 2 in any deck: a third would make it a must-play |
| Underdog's Gambit (`C-27`) | 3 (3) | When an opposing unit attacks, if you control fewer units than your opponent, destroy it. | a plain "destroy" for 3 when you are behind, in any deck |
| Mirrored Hall (`C-32`) | 4 (4) | When an opposing unit attacks, create a token copy of it under your control. | a copy of the attacker: it trades with it or better |

## The trap rules, checked

- **The limit: three set traps a player.** Unchanged. A fourth cannot be played (the card stays in hand, nothing is paid). The
  battle screen's player summary says "Traps set: 2 of 3". The Tripwire Treads make it four for their wearer only.
- **How visible a set trap is.** Every set trap lies face down in a small fan beside its owner's Infrastructure row, in the
  owner's own sleeve, so the count of each side's traps reads at a glance. You can hover or click your own to read it; hovering
  the enemy's says "Face-down Trap" and that it springs by itself when its condition is met. The log says "X sets a trap". A
  sprung trap is turned up and waits in the middle of the table to be read before it goes to the Refuse Pile. Nothing was
  changed here: it already works as a hidden-information mechanic should, and no equipment reveals a set trap.
- **Whether the AI sets traps sensibly.** It does set the traps it draws. But it valued every set trap the same (3 points times the odds of its condition), so it had no reason to
  spend 4 energy on Trash Can Lid Slam when Tripwire scored the same for 1. **Changed:** a set trap is now worth more the more
  it costs (three quarters of the old value at cost 1, the old value at cost 2, a quarter more per energy above, at most
  double). In the sims a deck with three copies of a trap set at least one in 86 of 162 games before the change and in 114 of 162
  after (Trash Can Lid Slam: 8 of 18 games before, 12 of 18 after). And its check of "attack N or less" traps read the number 3 from the code, not from the card: it reads the card now.
- **Whether the AI plays around traps.** It does not, and that is deliberate in the code: the opponent's set traps are hidden
  from everything the AI looks at, so it cannot peek. It also does not hold back because a trap is set. I left that alone: the
  rules give little room to play around an attack trap (all attackers are declared together and the trap takes the strongest),
  and an AI that stops attacking into two face-down cards would change how every fight paces, which is on your "do not
  change" list. It is listed as a decision in the report.

## The sims

Each number is the win rate of the player's seat, played by the same AI that plays your seat in every balance sim. The samples
are small (a game takes 3 to 6 seconds, one Godot at a time, 20 minutes a batch): **read the "All" rows; a single row can be
off by 15 to 20 points by chance.** "Before" is the cards as they were this morning; "after" is tonight's cards and the AI's
better valuation of its own traps together. Tables: `docs/design/sim/dec05/`; rerun: `bash tools/run_trap_sims.sh after`.

**Read the "Gap" columns, not the raw rates.** The plain decks moved between the two runs as well (a drafted deck and its
rivals hold tuned traps of their own, and the AI changed), so the fair measure is what the traps did to a deck inside one run:
the trap deck's win rate minus its plain twin's, on the same seeds.

**What they say, plainly.**
- **Before, your view held in every measurement:** a deck that swapped cards for traps lost more (11 points in the main game,
  10 in drafts, 6 for three copies of one trap).
- **After, a trap deck still wins less than its plain twin in the AI's hands:** 9 points less in the main game, 5 less in
  drafts, 7 less for single traps. The gaps moved by 2, 5 and -1 points, which is inside the noise of samples this size. **The
  sims cannot show that the pass made traps good; they do show it did not make them warp anything.** No trap deck beat a
  standard deck, and no single trap lifted its deck.
- **Why the sim undersells traps.** It swaps a deck's own cards for traps blindly (eight spells out, eight traps in), and the
  AI sets a trap as soon as it can afford it, without baiting an attack or holding the trap for the turn it matters. A person
  does both. The Refusemancer reference deck is the clearest case: with its spells gone it wins 12 to 17 % either way.
- **So the tuning rests on the yardstick above (each trap now beats the spell of its cost), not on these win rates.** Whether
  traps now feel worth a deck slot needs a person playing a trap deck. If they still feel weak after that, a second pass is
  cheap (the script and the audit expectations are table-driven). It is a decision in the report.

**Trap-heavy decks against standard decks (the main game's reference decks at level 14; eight traps in place of the deck's spells)**

| | Standard deck (before) | Trap-heavy deck (before) | Gap before | Standard deck (after) | Trap-heavy deck (after) | Gap after | Games each |
|---|---:|---:|---:|---:|---:|---:|---:|
| Beefcake | 58 % | 54 % | -4 | 54 % | 54 % | +0 | 24 |
| Gourmand | 67 % | 62 % | -4 | 75 % | 67 % | -8 | 24 |
| Necrocrat | 54 % | 50 % | -4 | 54 % | 54 % | +0 | 24 |
| Refusemancer | 46 % | 12 % | -33 | 46 % | 17 % | -29 | 24 |
| **All** | **56 %** | **45 %** | **-11** | **57 %** | **48 %** | **-9** | 96 (about +/-10 points on each rate) |

**Draft trap picks (a Classic Draft deck with its six weakest picks swapped for traps of its Path, against the draft's three rivals)**

| | As drafted (before) | With six traps (before) | Gap before | As drafted (after) | With six traps (after) | Gap after | Games each |
|---|---:|---:|---:|---:|---:|---:|---:|
| Beefcake | 92 % | 83 % | -8 | 88 % | 83 % | -4 | 24 |
| Gourmand | 67 % | 54 % | -13 | 71 % | 67 % | -4 | 24 |
| Necrocrat | 96 % | 88 % | -8 | 92 % | 83 % | -8 | 24 |
| Refusemancer | 75 % | 62 % | -12 | 100 % | 96 % | -4 | 24 |
| **All** | **82 %** | **72 %** | **-10** | **88 %** | **82 %** | **-5** | 96 (about +/-8 points on each rate) |

**Single traps (three copies in place of a drafted deck's three weakest picks)**

| | Without it (before) | With three copies (before) | Gap before | Without it (after) | With three copies (after) | Gap after | Games each |
|---|---:|---:|---:|---:|---:|---:|---:|
| Trash Can Lid Slam (`BR-09`) | 78 % | 61 % | -17 | 78 % | 61 % | -17 | 18 |
| Tripwire (`C-16`) | 89 % | 83 % | -6 | 89 % | 78 % | -11 | 18 |
| Emergency Rations (`C-18`) | 89 % | 83 % | -6 | 89 % | 72 % | -17 | 18 |
| Sent Back to the Kitchen (`G-17`) | 72 % | 67 % | -6 | 67 % | 61 % | -6 | 18 |
| Dead on Arrival (`GN-05`) | 67 % | 67 % | +0 | 83 % | 78 % | -6 | 18 |
| Death Cap (`GRN-02`) | 67 % | 61 % | -6 | 94 % | 89 % | -6 | 18 |
| Littering Citation (`NR-07`) | 78 % | 67 % | -11 | 89 % | 89 % | +0 | 18 |
| Rusty Spring Trap (`R-14`) | 72 % | 72 % | +0 | 100 % | 100 % | +0 | 18 |
| Turf War (`R-15`) | 72 % | 72 % | +0 | 100 % | 94 % | -6 | 18 |
| **All** | **76 %** | **70 %** | **-6** | **88 %** | **80 %** | **-7** | 162 (about +/-6 points on each rate) |

## Unstable Rift and Gym Rat (Part B)

| Card | Paths | Cost | Text | Why |
|---|---|---|---|---|
| Unstable Rift (`C-33`) | C | 3 (3) | At the start of your turn, deal 2 damage to a random unit. -> **At the start of your turn, deal 4 damage to a random unit.** | the owner: it should reward a deck with few units |
| Gym Rat (`BR-01`) | BR | (B)(R) (2) | Exhaust, use a Garbage: create an Iron. -> **Exhaust, eat garbage: create an Iron.** | the owner: the game's term is "eat" |

**Gym Rat and "eat".** The card now reads "Exhaust, eat garbage: create an Iron." (every other card writes the cost as "eat
garbage", so that is the wording used; the Glossary's entry is "Eat Garbage"). The behaviour changed with the word, as you asked:
"eat" is the game's cost of 1 energy and a Garbage, so Gym Rat's ability now costs 1 energy, is free with a Raccoon, and counts
for "whenever you eat garbage" (Trash Panda Powerlifter makes an Iron from it). Before, it used the Garbage with no energy.

**The other cards that say "use" for Garbage** (nine; none was changed). "Use" costs no energy and does not count as eating, so
turning any of them into "eat" makes it dearer:

| Card | Text | Would "eat" fit? |
|---|---|---|
| Farm-to-Table Chef (`GR-01`) | Exhaust, use a Garbage: create an Ingredient. | **Yes: Gym Rat's twin.** Recommended, if you want the two alike |
| Raised Bed (`R-11`) | Use a Garbage: put a buff on target unit you control. Once per turn. | Possibly (one Garbage, a Refusemancer Wonder) |
| The Verdant Vines (`GR-13`) | At the start of your turn, you may use a Garbage. If you do, create two Ingredients. | No: a start-of-turn choice, not an activated cost |
| The Recycling Center (`R-26`) | Use two Garbage: return target card from your Refuse Pile to your hand. | No: two at once ("eat garbage twice" would cost 2 energy) |
| Compost Tea (`R-38`) | As an additional cost to play this, use two Garbage. | No: an additional cost of a spell |
| Fermentation Cellar (`GR-08`) | Use a Garbage and an Ingredient: put two buffs on target unit you control. | No: a mixed cost |
| Compost Kitchen (`GR-09`) | Use two Garbage: create a 3/3 Compost Golem token. | No: two at once |
| Landfill Permit Office (`NR-04`) | Use two Garbage: create a Red Tape. | No: two at once |
| Scrapyard Gauntlets (`BR-14`) | Use two Garbage: attached unit brawls target unit. | No: two at once |

(The Competitive Eater, `GRB-04`, says "Use an Ingredient and a Garbage": a mixed cost, also left.)

## The two trap boots

| | Tripwire Treads | Snapback Sneakers |
|---|---|---|
| Slot, rarity | Boots, Uncommon | Boots, Uncommon |
| Text | You can have one more trap set at a time. The first trap you set each duel costs 1 less. | Whenever one of your traps springs, draw a card. |
| Where | **Granny Gristle's Compost Grange, the Verdant Dump**, from the first visit, 500 gold (an Uncommon's price, the same as the Hall Pass Slippers at the Buffet) | **The prize of Octavia Eightfold's first Puzzle Table, "The Tea Garden Grows"** (with its 150 gold, 120 XP and General Pack). A save that had already won that table is given the Sneakers the next time the Puzzle Tables are opened |
| Why there | The Dump is the zone that uses the most traps: the Refusemancer enemy decks hold 19 traps (Necrocrat 11, Beefcake 9, Gourmand 9), and the Path has the most trap cards | The Tea Garden grows one sprout a turn: its answer is a trap for each sprout (two of the decks it was tested with are trap decks). It paid no equipment before |
| Power | Modest: one energy once a duel, and room for a fourth trap | Medium: each trap replaces itself, only if it springs |
| Draft pool | yes | yes |
| Icon | a stand-in (the Traveler's Boots) until `ICON-EQ-TRIPWIRETREADS` arrives | a stand-in (Dex's Matching Pair) until `ICON-EQ-SNAPBACKSNEAKERS` arrives |

Both are battle-only and go through two new rule kinds (`FIRST_TRAP_COST_CHANGE`, `ON_TRAP_SPRUNG_EFFECT`), added at the end of
the list so saved games keep their numbers. The equipment audit plays both in both seats (94 pieces and stacks, 0 failing).

## The Google Sheet cells to update

The row numbers are those of `data/source/card_list.csv`, which is the sheet's own export (row 1 is the header). Column D is
"Casting Cost", column F is "Card Text/Effect".

| Card | Row | Cell | New value |
|---|---:|---|---|
| Reclaimed Land (`R-13`) | 15 | D15 (Casting Cost) | `1(R)` |
| Rusty Spring Trap (`R-14`) | 16 | F16 (Card Text/Effect) | When an opposing unit attacks, deal 4 damage to it. |
| Turf War (`R-15`) | 17 | F17 (Card Text/Effect) | When an opposing unit attacks, the unit you control with the highest attack gets +1/+1 until the end of the enemy's turn, then brawls it. |
| Recycling Day (`R-16`) | 18 | D18 (Casting Cost) | `1(R)` |
| Recycling Day (`R-16`) | 18 | F18 (Card Text/Effect) | When your opponent plays a Tool or Wonder, destroy it and create two Garbage. |
| Second-Hand Life (`R-24`) | 26 | F26 (Card Text/Effect) | When a unit you control dies, return it to your hand and create two Garbage. |
| Bulk Trash Day (`R-31`) | 33 | D33 (Casting Cost) | `1(R)(R)` |
| Sent Back to the Kitchen (`G-17`) | 59 | D59 (Casting Cost) | `1(G)` |
| Sent Back to the Kitchen (`G-17`) | 59 | F59 (Card Text/Effect) | When an opposing unit attacks, send it back to its owner's hand and create an Ingredient. |
| Health Code Violation (`G-24`) | 66 | F66 (Card Text/Effect) | When an opposing unit enters, send it back to its owner's hand and create two Ingredients. |
| Late Fee (`N-11`) | 132 | F132 (Card Text/Effect) | When your opponent plays a card that costs 4 or more, they lose 3 HP and you create a Red Tape. |
| Invisible Ink (`N-12`) | 133 | F133 (Card Text/Effect) | When an opposing unit enters, exhaust it. It doesn't refresh during its controller's next turn. Create a Red Tape. |
| Service Charge (`N-36`) | 157 | F157 (Card Text/Effect) | When your opponent plays their second card in a turn, they lose 3 HP and you create a Red Tape. |
| Expired Goods (`GR-05`) | 167 | D167 (Casting Cost) | `(G)(R)` |
| Expired Goods (`GR-05`) | 167 | F167 (Card Text/Effect) | When your opponent plays a Tool or Wonder, destroy it and create two Ingredients. |
| Leftovers (`GR-06`) | 168 | F168 (Card Text/Effect) | When a unit you control dies, create two Garbage and two Ingredients. |
| Today's Special (`GR-14`) | 176 | D176 (Casting Cost) | `1(G)(R)` |
| Today's Special (`GR-14`) | 176 | F176 (Card Text/Effect) | When an opposing unit attacks, Plate it and create a Garbage and an Ingredient. |
| Dead on Arrival (`GN-05`) | 185 | F185 (Card Text/Effect) | When an opposing unit with defense 4 or less enters, destroy it and create an Ingredient. |
| Carb Load (`GB-04`) | 203 | F203 (Card Text/Effect) | When an opposing unit attacks, units you control get +2/+2 until the end of the enemy's turn. Create an Ingredient. |
| Rat Swarm (`NR-06`) | 223 | F223 (Card Text/Effect) | When an opposing unit attacks, create four 1/1 Rat tokens. |
| Littering Citation (`NR-07`) | 224 | D224 (Casting Cost) | `(N)(R)` |
| Littering Citation (`NR-07`) | 224 | F224 (Card Text/Effect) | When your opponent creates a token, they lose 3 HP and you create two Garbage. |
| Ghostly Garbage (`NR-08`) | 225 | D225 (Casting Cost) | `(N)(R)` |
| Ghostly Garbage (`NR-08`) | 225 | F225 (Card Text/Effect) | When an opposing unit dies, create two 1/1 Rat tokens and a Garbage. |
| Death Grip (`NB-11`) | 246 | D246 (Casting Cost) | `(N)(B)` |
| Wrestling Ring Ambush (`BR-07`) | 261 | F261 (Card Text/Effect) | When an opposing unit attacks, the unit you control with the highest attack gets +3/+3 until the end of the enemy's turn, then brawls it. |
| Swole Revenge (`BR-08`) | 262 | F262 (Card Text/Effect) | When a unit you control dies, put three buffs on target unit you control. |
| Trash Can Lid Slam (`BR-09`) | 263 | F263 (Card Text/Effect) | When an opposing unit enters, deal 6 damage to it. |
| Trash Avalanche (`BR-15`) | 269 | F269 (Card Text/Effect) | When an opposing unit attacks, deal 6 damage to each attacking unit. |
| Greased Pig (`GRB-01`) | 273 | D273 (Casting Cost) | `(G)(R)(B)` |
| Greased Pig (`GRB-01`) | 273 | F273 (Card Text/Effect) | When an opposing unit attacks, it gets -4/-0 until the end of the enemy's turn. Create an Ingredient, a Garbage, and an Iron. |
| Death Cap (`GRN-02`) | 284 | F284 (Card Text/Effect) | When an opposing unit enters, it gets -4/-4 permanently. |
| Recycled Remains (`GRN-06`) | 288 | D288 (Casting Cost) | `1(G)(R)(N)` |
| Recycled Remains (`GRN-06`) | 288 | F288 (Card Text/Effect) | When a unit you control dies, Reinstate it at the start of your next turn with two buffs, and create an Ingredient. |
| Condemned Building (`NBR-01`) | 303 | D303 (Casting Cost) | `(N)(B)(R)` |
| Tripwire (`C-16`) | 334 | F334 (Card Text/Effect) | When an opposing unit attacks, it gets -3/-0 until the end of the enemy's turn. |
| Emergency Rations (`C-18`) | 336 | F336 (Card Text/Effect) | When your HP drops to 5 or less, gain 5 HP. |
| Unstable Rift (`C-33`) | 351 | F351 (Card Text/Effect) | At the start of your turn, deal 4 damage to a random unit. |
| Gym Rat (`BR-01`) | 255 | F255 (Card Text/Effect) | Exhaust, eat garbage: create an Iron. |
