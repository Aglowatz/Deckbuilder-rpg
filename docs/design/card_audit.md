# The card and mechanics audit (Nov 29 night)

**Goal:** every card and mechanic does exactly what its text says, for the player and for the AI, with no crashes or exploits.

**In one paragraph.** A harness now plays every one of the 371 cards and tokens on a known board, in the player's seat and in the AI's seat, and checks the result against an expectation written from the card's text: 950 cases, twice each. It checks every keyword against the glossary on every unit, runs 76 risky combinations with a loop guard, plays all 18 items, and lets the real AI take a turn with each card. The first complete run found **five real bugs** (one Epic card that did nothing at all, one spell that was free, one Tool whose main ability never worked, one card that ignored Untouchable, one AI answer that locked its own unit for the rest of the fight); all five are fixed, each with a test. Three wordings were corrected. Nine things are yours to decide and six texts read two ways; nothing was changed for those. No loop and no infinite combo was found. No balance number was touched.

| | |
|---|---|
| Cards and tokens audited | **371** (342 cards, 29 tokens and resources), 950 cases, each in both seats |
| Pass | **348** |
| Pass, with a text that reads two ways | 6 |
| Fixed in code | **5** |
| Fixed in text | **3** |
| A decision for you (nothing changed) | 9 |
| Failing now | 0 |
| Keywords | all 13, on every unit card and token (150 units), both seats |
| Interactions | 76 scenarios, 0 failing, 0 loops |
| Items | 18 items and the once-a-battle rule (two uses with the Extra Pocket), 0 failing |
| The AI's own turn with each card | 342 turns, 0 errors; it played 332 of the cards (see "The AI") |

Every card's row is in **`docs/design/card_audit_table.md`** (generated).

## Rerun it before a release

```
bash tools/card_audit/run.sh                 # everything, with the AI pass: about 3 minutes, headless, touches no save
python tools/card_audit/text_pass.py         # the wording checks
python tools/card_audit/report.py            # rewrites docs/design/card_audit_table.md and prints the counts
bash tools/card_audit/run.sh --only="^N-"    # one set (a regex of card ids; "^X-" the interactions, "^I-" the items)
```

It is also in the test suite: `tests/core/game/test_card_audit.gd` (16 tests, about 85 seconds) runs every card, keyword, interaction and item, the AI on a sample of cards, and one test for each bug below.

## How it works

- **The board.** The same for every card: three units on each side with different sizes, an Untouchable enemy unit (so every targeted card proves it cannot aim at it), a blank Tool and Wonder on each side, three of every resource, a Contract, Infrastructure of every Path, known decks and Refuse Piles, 20 of 30 HP. The header of `tools/card_audit/card_audit.gd` lists it by name.
- **The expectation, written from the text.** `tools/card_audit/expected/*.json` has one entry per card: the keywords the text names, and one or more cases. A case is a list of steps (`play E2`, `attach M2`, `act 0 E3`, `nextturn`, `oppattack E1`, `kill M1`, `ans 1`...) and checks (`= dmg E2 2`, `= hp opp -4`, `= res me iron +1`, `= stat M2 5/3`, `= targets 0 U`, `= self refuse me`...). Nothing in an entry is taken from the card's script: where the script and the text disagree, the case fails.
- **What every case checks without being asked:** the energy paid is the card's cost; the card ends up where its type says (field, Refuse Pile, set as a trap); and after every single step: no choice left waiting, nothing mid-resolution, no card in two places, no unit on the field with lethal damage or 0 defense, no Tool attached to a unit that is gone, HP not over the maximum, somebody can act. Then two more turns each are played out to see that nothing breaks later ("this turn" effects ending, delayed effects landing).
- **Keywords.** For every unit: the keywords of the text against the card's own list, then each keyword's behaviour as the glossary states it, and the opposite for a unit without it (a unit without Hustle cannot attack the turn it arrives; one without Overtime is exhausted by attacking; Bulldoze carries over a 0/1 blocker and nothing else does; Toxic kills a 0/20 blocker; Sucker Punch takes no damage from a 9/1 blocker; Flying and Elusive against ground, flying and Swat blockers; Nourish heals by the damage dealt; Untouchable against the opponent and against its own controller; Unbreakable against damage, destroy and Shred).
- **The AI.** Each case runs in seat 1 as well as seat 0 (the rules must not care who plays). Separately the real AI takes a whole turn with the card in hand on the standard board: every action it chooses must be accepted by the game, and the same "nothing broken" checks run after each.
- **Loops.** Any step that needs more than 60 choices, or makes more than 1,500 game events, or an AI turn of more than 60 actions, is a failure.

## What was wrong, and is fixed in code

| Card | What happened | The fix |
|---|---|---|
| **Recipe for Wonder** (G-31, Epic) | "Pay 1(G), use three Ingredients, destroy this Tool: put a random Wonder from your deck onto the field." It took all of the cost and put nothing onto the field, every time. The engine's card lookup never searched a deck. | An effect that names a card of a deck finds it there (`AbilityOps._find`). |
| **Final Meal Request** (GN-10) | "As an additional cost to play this, destroy a token you control." A Contract was accepted as the token and then left on the table, so with a Contract out the spell (draw two cards) had no extra cost, every time. | A Contract paid as the cost is used up. A unit token the player picks is still the one destroyed. |
| **Salvaged Exoskeleton** (NBR-05, Epic) | "When attached unit dies, Reinstate it and destroy this Tool." The unit was never Reinstated: the Tool heard of the death before the unit had reached the Refuse Pile, found nothing, and destroyed itself. | The Tools a unit wore hear of its death once it is in the Refuse Pile. Adventurer's Pack and the Silver Serving Platter, which use the same moment, are checked too. |
| **Black Tie Brawl** (GBN-04, Epic) | "Each unit you control brawls a different target unit you don't control." It brawled Untouchable units. | Units its controller cannot target are left out. |
| **Barbell of the Ancients** (B-30), in the AI's hands | "You may have attached unit get an additional +3/+0... If you do, it doesn't refresh during your next turn." A seat that answers by itself said yes at every combat, also when the unit was already exhausted; so after its first swing the AI's unit never refreshed again. | It declines while the unit is exhausted (`AbilityOps._decide`). A player who is asked is not affected. |

One display fix came out of the text pass: **four glossary explanations never appeared on the cards that needed them**, because a card's tooltip only matched the glossary's exact spelling: "Eat garbage: ..." at the start of a sentence (Possum Prowler, Community Compost Bin, Truck Tire and others), "brawls" (Alley Scrap, Turf War), "two buffs" (Swole Revenge, Grim Repper), and "send it back to its owner's hand" (every Gourmand bounce card). They show now (`KeywordInfo.mentions`).

## What was fixed in text

| Card | Before | Now |
|---|---|---|
| Requisition Form (N-18) | "Draw 2 cards." | "Draw two cards." (as every other card writes it) |
| Membership Cancellation (NB-06) | "Destroy target tool or wonder." | "Destroy target Tool or Wonder." |
| Recipe for Disaster (GB-09) | "...deal 4 damage divided as you choose among any number of target units." | "...deal 4 damage divided among up to four target units. It finishes off what it can first." The player chooses the targets; the game divides the damage, and always has. |

The sheet's CSV (`data/source/card_list.csv`) carries the three changes; **your Google Sheet does not**: `python tools/card_audit/text_fixes.py` lists them.

## Decisions for you (nothing was changed)

1. **Traps that watch your own side spring on your own turn too.** Permission to Die - Denied, Second-Hand Life, Leftovers, Recycled Remains, Swole Revenge, Death Grip, Emergency Rations and Back From the Heap fire whenever their condition is met: a unit you destroy as a cost, or a "lose 1 HP" you pay, can spring them (I've Made a Huge Mistake on your 5/5 with Permission to Die set: draw two, gain 5, keep the 5/5). The glossary says a trap springs "on your opponent's turn". *Recommend: keep the behaviour, which is what each card's own words say, and let the glossary's Trap line say "when its condition is met".*
2. **Emergency Rations and Back From the Heap save you from a lethal hit.** At 3 HP, 5 damage springs the trap, which heals before the loss is checked. *Recommend: keep.* It has always played this way and it is the fantasy of both cards.
3. **Waste Manager's "use a token" is paid with a resource** (NR-02). The game counts the four resources as tokens for this one cost and uses the cheapest thing; the glossary says resources are not tokens. *Recommend: unit tokens and Contracts only.* It makes the card dearer, so it is yours to call.
4. **The Heap of Rubbish says "You lose 1 HP" and takes none** (JUNK-01, the Capital's Clutter rule). Playing it costs 1 energy and removes it. *Recommend: keep the behaviour and make the text "Pay 1 to throw it away."*
5. **The AI never plays Processing cards** (Processing Delay, Pending Approval) **or Resting In Peace Clause.** An effect that changes nothing this turn is worth nothing to its search. The "necro_control" enemy deck holds two Processing Delays it will not use. *Recommend: swap them for Pink Slip in that deck*; teaching the AI to value delayed effects is the better fix and a bigger one.
6. **Mortimer Grimsby in a board wipe** sees only the deaths that come before his own (units destroyed together die in board order). *Recommend: leave.*
7. **A Tool stays on a unit that changes sides** (Unconscionable Contract) and works for the new controller until its owner moves it. *Recommend: leave, or make Tools fall off a stolen unit.*
8. **Yeet with an Unbreakable unit** does not destroy it. No collectible card is Unbreakable. *Recommend: leave.*

(Items 6 to 8 are edge cases recorded so they are known, not requests.)

## Texts that read two ways (they pass as the game plays them)

| Card | The question |
|---|---|
| Mount Trashmore (R-29), Sir Loin (GB-13) | "Use any number of Garbage / Ingredients": the game always uses all of them. "Use all your Garbage" would say so. |
| Push Broom of Undeath (N-10) | "Destroy up to two target resources": the game picks them. |
| Black Tie Brawl (GBN-04) | "A different target unit": the game pairs the units (strongest of yours first, against the best trade). |
| The Ultimate Cardio Machine (B-31) | A unit that enters without Hustle gains Hustle and does not then get the +2/+1 for entering with Hustle. |
| Announcer Grand Bellows (C-36) | "Choose a unit you control and an enemy unit" follows the targeting rules (not an Untouchable one). |
| Elowen Vey's token (T-24) | Its text names two abilities that live in the Lab's boss fight, not on the token. |

Rules the audit confirmed and that are worth knowing: a unit cannot use ANY of its abilities the turn it enters unless it has Hustle (not only the ones that exhaust it); Tools and Wonders can be used the turn they are played; a Contract is a token and is not a resource; healing stops at the maximum HP; drawing from an empty deck loses the game and burying or peeking does not; "destroy all units" kills a unit that "can't be damaged"; -X/-X kills an Unbreakable unit and Shred removes it; a Plated unit is a token and leaves no card in the Refuse Pile; a buried Clause is gone; the game has no limit on units in play (24 were tried).

## The interactions tested (76)

All in `tools/card_audit/interactions.json`, each with a line saying what it tests; the table file lists them with their results.

- **Free and changed costs:** the Raccoon with Possum Prowler, Conscripted Constrictor ("eat twice") and Trash Panda Powerlifter, with no Garbage and with one; the opponent's eats are not free; Agnes's Appeal; a first-card discount; a discount never below zero and never paying pips or an additional cost; The Big Unit's Team Leader price under a discount and under Mr. Tiggle's tax; two Departments of Final Approvals.
- **Resource engines:** Iron Filing Clerk (bound by energy: twelve uses with twelve Infrastructure), the Clerk with Running Tab (12 HP in one turn with twelve Infrastructure, a strong late combo, not a loop), The Infinite Pantry with Harvest Festival (both double: 8 Ingredients from a Lunchbox), Recyc-lops under Harvest Festival, The Mother Heap with Rat King Bureaucrat and with the Landfill Permit Office and the Cooking Academy.
- **Wipes against "when dies":** Mass Layoffs with The Breakroom, Soul Food Kitchen and The Afterlife Gym; with Mortimer; Protein Farts with Fungal Undertaker; a wipe with Permission to Die - Denied set.
- **Sacrifice and recursion:** two effects that Reinstate the same unit (it comes back once); a delayed Reinstate of a card that was Shredded meanwhile, or that is already back; Reclamation Order on a token; Bone-afide Strongman Shredded while Processing; Necro Cat fed to the Academy; a sacrifice into a reinstating trap.
- **Zero, full and empty:** X = 0 and X too big; hands of 11 and 13 cards; four units sent back into a full hand; drawing, peeking, burying, searching and Wheel the Table with empty or tiny decks; Clauses in a wheeled deck; a buried Clause; 18 and 24 units in play.
- **Tools:** moving a Tool; no second attach in a turn; the wearer sent back, stolen, Plated, or a token that dies; two Tools on one unit.
- **The opponent's turn:** two traps on one attacker; a trap on an Untouchable attacker; a trap removing one of two attackers before blocks; Turf War with no unit; a fourth trap; the two "HP drops" traps at a lethal hit; Mirrored Hall copying a unit with an enter effect.
- **Protection:** a protected unit against damage and against "destroy all"; Unbreakable against damage, destroy, -2/-2, Shred, Plate and Toxic; Untouchable against Iron, Red Tape and a Contract; a stolen unit that dies; a stolen token sent back; Red Tape under zero attack; healing at the maximum; a "lose 1 HP" cost at 1 HP.

**Loops found: none.** The closest things are bound by energy (the Clerk) or by "once per turn".

## The AI

The AI's whole turn with each of the 342 playable cards produced no illegal action, no stuck state and no loop. It played 332 of them. The ten it kept in hand on this board: Dry Scoop, Yeet, Shred the Evidence, Working in Your Own Casket, Mandatory Optional Team Meeting (nothing Necrocrat in its Refuse Pile), Dead Weight, Compost Tea (it was not hurt) and the three in decision 5.

## Left

- **Encounter rules** (Echo, Mirrors, "copy the first trap", the bosses' scripted events) were not put through the harness; they have their own tests (`test_scripted_encounters`, the zone fight rule tests). The harness's `mod` step can carry them.
- **Equipment** other than the Extra Pocket was not audited here (the equipment audit of Nov 26 night covers it).
- **Your Google Sheet** needs the three wordings.
- The text pass still lists 17 cards: 16 write the mechanic "Eat garbage" with a small g (the glossary's entry is "Eat Garbage"; they are consistent with each other and the tooltip now finds them), and Elowen Vey's token.
