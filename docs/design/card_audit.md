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

---

# Dec 3: your answers, "any number", and the audit extended to equipment and encounter rules

Everything above is the audit of Nov 29 night as it was written. This part is what changed on Dec 3 (brief
`docs/prompts/fable_dec03_day_v2.md`): your answers to its decisions, the "use any number" choice, and two new audits that run
with the same harness.

| | Now |
|---|---|
| Cards and tokens | 371, **980 cases**, each in both seats: 0 failing |
| Fixed in code since Nov 29 | Waste Manager, Littering Citation, Something Out of Nothing (the token rule); Sir Loin, Mount Trashmore (a real choice); the AI and delayed effects |
| The AI's own turn with each card | it plays **335** of 342 (it now plays Processing Delay, Pending Approval and Resting In Peace Clause) |
| **Equipment** | **81 pieces and 11 stacks**, both seats: 0 failing; 3 texts corrected |
| **Encounter rules** | **182 rules** in 91 rule sets: 170 probed against their own numbers, 12 covered by named tests; 0 failing; the text pass: 0 findings |

```
bash tools/card_audit/run.sh                    # everything: cards, interactions, items, equipment, encounter rules (about 4 minutes)
bash tools/card_audit/run.sh --only="^E-"       # the equipment only ("^R-" the encounter rules, about 30 seconds together)
python tools/card_audit/rules_text_pass.py      # every rule's panel text against its own numbers
python tools/card_audit/report.py               # rewrites docs/design/card_audit_table.md (now with Equipment and Encounter rules)
```

In the test suite: `tests/core/game/test_gear_audit.gd` (9 tests, about 25 seconds), beside `test_card_audit.gd`.

## Your answers to the Nov 29 decisions

1. **Traps spring whenever their condition is met, on either turn: kept.** The Glossary and the card tooltip say so now. No trap
   card says "on your opponent's turn" in its own text, and none is opponent's-turn-only by rule (most can only meet their
   condition then: "an opposing unit attacks").
2. **Emergency Rations and Back From the Heap save you from a lethal hit: kept**, with a test.
3. **A token is everything on the table that is not a resource or a card**: see the next section.
4. **The necro_control deck** runs five Pink Slips (its two Processing Delays are gone), **and the AI plays delayed cards**: its
   evaluation counts what is on its way (`AIEvaluator.pending_value`: a Processing effect is worth 60 to 75 % of what it will
   do, a Clause in the other deck 30 % of a 2/2).
5. **The Forgotten Cave's first three picks:** untouched.
6. **The Buffet's cloche, cake stands, pots and flour sacks** take no tree tint; **the Heap of Rubbish** reads "Pay 1 to throw
   it away."

## The token rule

**Everything on the table that is not a resource or a card is a token: unit tokens and Contracts.** Nothing else sits on the
table (a Clause is a token card inside a deck, Shredded as it is drawn; buffs and Processing are states of a card). The engine,
the Glossary and the cards now agree: every "token" check takes any token and never a resource or a card.

| Card | Its text | Before | Now |
|---|---|---|---|
| **Waste Manager** (NR-02) | "Exhaust, use a token: return target unit from your Refuse Pile to your hand." | paid with the cheapest thing, usually a resource | paid with a unit token or a Contract only; with twelve resources and no token it cannot be used |
| **Littering Citation** (NR-07) | "When your opponent creates a token, they lose 1 HP and you create a Garbage." | sprang on the first resource the opponent made (their next Infrastructure): in practice always | springs on a unit token or a Contract only. **Narrower than it played** |
| **Something Out of Nothing** (GRN-08) | "Create a copy of each token you control. Then choose a token you control; each other token you control becomes a copy of it." | also doubled every resource | copies unit tokens and Contracts. **Kept on purpose:** only unit tokens "become a copy" (six Contracts turning into six copies of the best unit would make it far stronger than it ever was) |
| Final Meal Request (GN-10) | "destroy a token you control" | a unit token or a Contract (since Nov 29) | the same; resources alone still cannot pay |
| Staff Appreciation Dinner, The Eternal Kitchen, Madame Mortadella | "tokens you control get / have..." | unit tokens (a Contract has no stats) | the same |
| Bone Broth Brewer, Ghoul Sommelier, Madame Mortadella, Landfill Permit Office | "whenever a token you control dies" | unit tokens | the same: "dies" is said of units; a Contract is used or destroyed |

Run before and after with the harness: the 60 cards that mention tokens, Contracts or Clauses pass both times except the three
whose behaviour was meant to change. No loop, no broken combo. The two things recorded as decisions (Littering Citation is
narrower; Contracts do not "become a copy") are in the report.

## "Use any number": a real choice

Three cards choose an amount: **Sir Loin, Prime Cut** ("use any number of Ingredients"), **Mount Trashmore** ("use any number
of Garbage") and **Grand Chef Escoffina** ("use X Ingredients"). No item, piece of equipment or encounter rule does. All three
get the picker (on each, holding resources back can matter); none became "use all". No card says "use all your..." today; the
engine has that second behaviour (`use_all(...)`), tested.

- **The picker** (`AmountPicker`): a pop-up with - and +, a slider, the number, what that amount does ("Deal 6 damage"),
  Confirm and Cancel. Mouse, keyboard (arrows, - and +, Home, End, Enter, Escape) and controller (left and right, A, B). It
  opens before the card is played, so Cancel takes the whole play back: nothing was paid.
- **When the card enters some other way** (Reinstated), the same pop-up asks in the middle of the effect, without Cancel.
- **A seat that answers by itself** (the AI, auto-play, the sim player) uses `AmountPolicy`: all of them, but no more than
  kills its target, exactly enough to finish the opponent, and it keeps back what another of its cards can still use this turn.
- The battle log says the amount ("You used 2 Ingredients for Sir Loin: Deal 4 damage"); the card tooltip and the Glossary
  explain "Any number".

## The equipment audit

Every piece in the game (the main game's and the draft pool's, all five slots) is worn in a short scripted fight and checked
against an expectation written from its text (`tools/card_audit/gear.json`), in both seats:

- **what a real duel looks like when it starts** with the piece worn, against the same duel without it: max HP, HP over the
  maximum, the opening hand, extra cards on the first turn and on the second, starting resources, damage or healing as the duel
  starts, who goes first, cards allowed per turn, item uses;
- **what happens on the card audit's board** with the piece worn: stats and keywords for the right units and no others
  (the right Path, not the opponent's), once-a-duel and once-a-turn limits (the first unit of the duel, the first spell or card
  of each turn, the first enemy unit of each turn), start and end of MY turns only, each death, each attack declared;
- **eleven stacks** of pieces from different slots: bonuses add up, the tighter play limit wins, cost cuts add and never go
  under zero, one death pays every death piece, the Toque's extra HP applies to the Ladle's heal, the Bin Lid's extra Garbage to
  the Gloves' two;
- **a draft wears the very same pieces** as the main game (a test), so their behaviour cannot differ; six pieces are kept out
  of drafts by the draft rules.

**Found:**

| Piece | What was wrong | What was done |
|---|---|---|
| **Dealer's Visor** | "Max hand size +2. Start every duel with 2 extra HP." The hand-size half did nothing: every hand is already at the 10-card limit | text and rule: "Start every duel with 2 extra HP." A replacement for the lost half is yours to choose |
| **Fair-Play Badge** | "Max HP +2. Max hand size +1." The same | "Max HP +2." |
| **Pantry Apron** | "Start every duel with 2 Ingredients, and whenever you create Ingredients, create 1 extra": a duel starts with 3 (its own extra one applies) | the text adds "(so you start with 3)"; starting with exactly 2 would be a balance change |

Known and left: "start every duel with N extra HP" gives nothing inside a dungeon run, where HP is carried from fight to fight
(logged Oct 27); a drafted Lucky Pack Wrapper's XP half follows the hero's own equipped pieces.

## The encounter rules audit

Every rule of every "Before the fight" panel in `data/encounters/modifiers.json` (the zone dungeons' fights, the castle, the
postgame fights, the town and arena fights, the Puzzle Tables: 182 rules in 91 sets):

- **does what its own numbers say**: the rule is built by the game's own `EncounterModifiers.build_rule`, worn by one seat, and
  probed (a +1/+1 rule gives exactly +1/+1 to its side's units of the right Path and nothing to the other side; "2 every 2nd
  turn" brings 2 on turns 2 and 4 and none on turn 1; a start-of-turn rule fires on its owner's turns only...). 170 rules of 26
  kinds are probed; the 12 others (always-block walls, banned card types, the mirror, Table 5's pick, notes) are named with the
  test that covers them;
- **says what its numbers are**: `rules_text_pass.py` checks every panel text for its rule's numbers, keyword and resource, and
  that a rule on your side speaks to "you": 0 findings (6 flagged lines were read and are right as written);
- **keeps its icon on screen**: every rule in effect in every fight of the game is covered by a badge (`RuleAudit`,
  `tests/test_rule_audit.gd`, unchanged and green);
- **ends with the fight or the run**: a rule lives in its fight's own game and cannot outlast it; run-only losses (the Specimen
  Trial's shred, a patrol's banned type, the distracted guard's card) restore the real deck after the run
  (`tests/test_nov25n_encounter_library.gd`, `tests/core/dungeon/test_fixes_nov4b_house_of_gains.gd`).

**Found: nothing wrong.** Two controls in the tests prove the probes do fail when a rule is built to do something else.

Not covered by a probe of its own: the dungeons' boons and curses, the Silver Reserve's boons and the event rooms' effects,
which are built in code rather than in the rule file. They were not re-audited today; they keep their own tests
(`tests/core/dungeon/test_boon_effects.gd`, `test_choice_nodes_nov19.gd`, `test_dungeon_events.gd`,
`tests/test_nov25n_gallery.gd` for the Silver Reserve, `tests/test_nov25n_encounter_library.gd` for the events and curses of
the library), all green in today's run.
