# Combat & Deck Rules (Locked Decisions)

Source of truth for game rules. `core/` implements this document; if code and this file
disagree, this file wins (or is deliberately updated first).

## Infrastructure and energy

- **Infrastructure** replaces lands. Infrastructure cards come in 4 types, one per **Path** (Beefcake,
  Gourmand, Refusemancer, Necrocrat - see `Affinity`). Players **activate** an infrastructure to gain **one energy of its
  Path**. Playing a card exhausts the infrastructure that pays for it (chosen automatically, or
  explicitly via `GameState.play`'s `activate_uids`).
- **Energy** (symbols: (B) Beefcake, (N) Necrocrat, (G) Gourmand, (R) Refusemancer; a number is generic): a card costs generic energy (payable by any infrastructure)
  plus one **pip** per colored energy, each of which needs an infrastructure of that exact Path.
  A **multi-Path (dual-Path) card** has pips of two Paths and needs energy from both (Part F).
- Terminology (see `data/source/design_guidance.csv`): Unit, Infrastructure (land), Energy (mana), Exhaust/Refresh
  (tap/untap), Activate (the act of using an ability, never a cost), Play (cast), Deck, Refuse Pile (graveyard), the field,
  Use (sacrifice a token or resource), Destroy, Shred (exile), Toss (discard), Bury X (mill), Reinstate, Send back, Brawl, Peek X,
  HP, Attack/Defense. The engine field for the tapped state is `CardInstance.exhausted`.
- A deck may use at most **2** Paths in the main campaign (a multi-Path card counts as BOTH of its Paths).
  The flag `postgame_unlocked` raises this limit to **4**.
- **Neutral** cards cost generic energy and fit any deck. There is no neutral infrastructure.
- The player starts with the neutral starter deck only, using basic infrastructure of a chosen
  primary Path; see `docs/design/starting_deck_and_affinity.md`.

## Resources (Brief 14)

There are exactly **four resources**: Iron (B), Red Tape (N), Ingredient (G), Garbage (R). They are token permanents kept in
their own zone per player (`PlayerState.resources`), created by basic Infrastructure and by card effects, and shown in the
resource tray in the battle UI. They are `CardType.RESOURCE` tokens; the kinds live in `ResourceKind`.

**Contract is NOT a resource.** It is a non-unit Necrocrat *token* (`CardType.TOKEN`, kept in `PlayerState.tokens` and shown in
its own token area with a counter). Everything else cards create (Contracts, Clauses, unit tokens, Snacks...) is a token, not a
resource. Effects that say "resource" (Hostile Takeover, Rusty Can Opener, Harvest Festival doubling, "whenever you use a
resource") never include Contracts; effects that say "token" (Waste Manager "use a token") do.

**What a token is (the owner's rule, Dec 3).** Everything on the table that is not a resource and not a card is a token: unit
tokens (Rats, Golems, token copies, a Plated unit) and Contracts. Every "token" check takes any of them and never a resource or a
card: "use a token" (Waste Manager), "destroy a token you control" (Final Meal Request), "tokens you control get..." and "when your
opponent creates a token" (Littering Citation). "Dies" is said of units only, so "whenever a token you control dies" hears unit
tokens; a Contract is used or destroyed, it does not die. A Clause is a token card in a deck, never on the table. One exception,
kept on purpose: Something Out of Nothing copies Contracts but only unit tokens "become a copy" of the chosen token.

| Resource | Path | What it does |
|----------|------|--------------|
| Iron | Beefcake | Pay 1, use an Iron: target unit gets +1/+1 until end of turn (Oct 18 rebalance; was +1 attack permanently). |
| Red Tape | Necrocrat | Pay 1, use a Red Tape: target unit gets -2/-0 until the start of the user's next turn (Oct 19; Oct 18 had it end at the start of the target controller's turn; before that -1 attack permanently). The shrink holds through the opponent's whole turn. |
| Ingredient | Gourmand | Does nothing alone; Gourmand cards spend it (Cook, golems, recipes). |
| Garbage | Refusemancer | Does nothing alone; Refusemancer cards spend it (Eat Garbage). |

| Token (not a resource) | Path | What it does |
|------------------------|------|--------------|
| Contract | Necrocrat | Pay 1, use a Contract: exhaust target unit. It doesn't refresh during its controller's next turn. |

- Playing a BASIC Infrastructure creates its Path's resource (Powerhouse: Iron, Ghost Town: Red Tape, Feastforge: Ingredient,
  Wasteworks: Garbage) - the basic's "When this Infrastructure enters" trigger, so putting a basic onto the field also does it.
  Special and dual-Path infrastructure never create resources. Nothing creates Contracts except cards (they are tokens, not resources).
- Uses of Iron, Red Tape and the Contract token are your-turn-only main-phase abilities, and the target may be any unit that
  you are allowed to target (Untouchable units cannot be targeted by the opponent's resources).
- "Use" a resource = remove it from your zone. "Shred" or "destroy" a resource (cards say which) also removes it.
- **Eat garbage** is a cost: pay 1 energy, use a Garbage (Raccoon: no energy). Oct 18 rebalance: eating costs **no HP** any more;
  the stronger Refusemancer abilities carry a written extra cost "lose N HP" instead (script cost `lose(N)`: Landfill Ox,
  Acid Vomitor, Poo-uid, Archdruid Compostella, Conscripted Constrictor and Tuskeroni), which can never reduce you to 0 HP.
- **Temporary effects** (Oct 18 rebalance): "until end of turn" ends in the end step of the current turn, whoever's turn it is;
  "until the start of its controller's next turn" (Red Tape) survives the end of the current turn and ends in the ready step of the
  unit's controller (`CardInstance.lingering`, `GameState.change_stats_until_turn_of`). Chancellor Clench doubles both resources:
  Iron +2/+2, Red Tape -4/-0.
- Floating energy: abilities like "Exhaust: add (R)" put energy in a pool that is spent before infrastructure and empties at the end
  of the turn; "add one energy of any Path" can pay any colored pip.
- Cards can create, use, double (Infinite Pantry, Harvest Festival), steal (Hostile Takeover), Shred and count resources.

## Card types and abilities (Brief 14)

Card types: **Unit, Spell, Trap, Tool, Wonder, Infrastructure**; Resources and Tokens are token permanents (`Resource`, `Token`).

- **Unit** - enters the field with Just Arrived (Hustle: can attack and activate at once). Units with an `Exhaust` ability
  cannot use it while it has Just Arrived unless they have Hustle.
- **Spell** - played on your turn, resolves, goes to your Refuse Pile.
- **Trap** - played face-down on your turn (max 3 set); springs whenever its condition is met, on either player's turn, resolves, goes to the Refuse Pile.
- **Tool** - a permanent. "Exhaust: attach to target unit you control" (your turn; it may be moved to another unit later) gives the
  attached unit its bonuses. One-shot Tools: "Destroy this Tool: ...". When the attached unit leaves the field the Tool stays unattached.
- **Wonder** - a permanent with static or repeatable effects.
- **Infrastructure** - one per turn from hand (`Mr. Tiggle`: two). Exhaust for 1 energy of one of its Paths. A basic one creates its
  Path's resource when it enters; special ones carry extra abilities; dual-Path ones produce either Path; any-Path ones any.

**Abilities.** *Activated* abilities (your turn only, main phase) list their real costs: `Exhaust`, `Overexert` (exhaust and don't
refresh next turn), `pay N` / `pay (G)` energy, `use N <resource>`, `use a token`, `eat garbage`, `destroy a unit you control`,
`destroy this Tool`, `lose N HP`, X costs ("use X Ingredients"); "Do this only once per turn" is tracked per ability. *Triggered* abilities fire
on either turn whenever their event happens: when a unit enters / dies / attacks / blocks, start of turn / beginning of combat /
end of turn, a resource is created or used, a token is created or dies, a player plays a card type, HP drops to a threshold,
an attached unit attacks/dies/damages. "As an additional cost to play this ..." costs are paid when the card is played.
Chosen targets are picked when a card is played or an ability activated (up to N for "any number"); triggered abilities that
name a target pick the best one automatically (the strongest enemy for harmful effects, the best ally for helpful ones).
"May" effects are taken when they help. Scripts are described in `docs/card_pipeline.md`.

**Keywords.** Flying (blocked only by Flying/Swat), Swat (can block Flying), Hustle, Bulldoze (excess damage to the player),
Sucker Punch (damage before others), One-Two Punch (both steps), Toxic (any damage destroys a unit), Nourish (damage heals you),
Overtime (attacking doesn't exhaust), Wallflower (can't attack), Elusive (can't be blocked), Untouchable (the opponent's cards,
abilities and resources can't target it), Unbreakable (can't be destroyed by damage or destroy effects; can still be Shredded,
sent back or reduced to 0 defense). There is no Guard: attackers attack the player.

**Terms.** Destroy (a unit dies and goes to its owner's Refuse Pile), Shred (removed from the game), Toss (discard), Bury X (the top
X cards of a deck go to its owner's Refuse Pile), Reinstate (a unit from a Refuse Pile enters the field, under your control if
you say so), Send back (to its owner's hand; tokens vanish), Plate (becomes a 1/1 Snack token with no abilities), Brawl (two units
deal damage equal to their attack to each other), Peek X (look at the top X, put any on the bottom), Buff (+1/+1 permanently),
Fertilize X (X buffs), Processing X (resolves at the start of your turn X of your turns from now), Gain control (the permanent
moves to your zones; a stolen unit dies into its owner's Refuse Pile), Overexert (see above).

**Order of events.** A permanent entering: the "unit enters" event first (so a Trap can destroy it before its own enter ability),
then its own enter ability. A unit dying: it leaves the field and sits in the Refuse Pile (tokens: nowhere) while its "when this
dies" ability and every "whenever a unit dies" ability resolve, so cards can return it; stats it read are the ones it died with.
Several traps/triggers on one event are all judged against the event as it happened, then resolve in turn order of the field.

## Turn Structure

**What a turn is (Fable pass Nov 10).** A *turn* is both players' turns: the first player acts, then the second, and that is Turn 1.
The HUD, the log, the boss "Setting Up" window ("from turn 3"), the result screens and the sims all count these turns
(`GameState.turn_number_of`). "Your turn" and "the enemy's turn" are the two halves. The engine's own counter `GameState.turn`
still advances once per half (1, 2, 3...), and every internal threshold keyed on it (the AI's stall rule, the item policy, "until the
start of its controller's next turn", Processing X) is unchanged, so nothing happens at a different moment than before: game turn
1-2 is Turn 1, 3-4 is Turn 2. Card text says "until the end of your turn" (or "the enemy's turn" for a trap that fired on theirs)
where it used to say "until end of turn"; the effect still ends in the end step of the half it was made in.

Start (ready, draw; the first player skips their first draw) → Main 1 → Combat → Main 2 → End.

- One infrastructure may be played per turn.
- Units have Just Arrived.
- Damage on units clears at end of turn.

## Combat

1. The attacker declares attackers.
2. The defender assigns at most one blocker per attacker.
3. Unblocked damage hits the player.

- Attacking units become **exhausted** and stay exhausted until their controller's next ready step,
  so they cannot block on the opponent's turn. **Overtime** units do not exhaust when attacking.
- Each blocker blocks at most one attacker.

## No Interaction Windows

- No instants, no stack, no priority.
- Traps are set face-down on your turn and trigger automatically when their condition is met.
- A player may have at most **3** traps set at a time (a fourth cannot be played until one has
  sprung). This cap is a base stat like max hand size, not a hard limit: dungeon rules, equipment
  or the final dungeon can raise it (`Modifier.Kind.MAX_TRAPS`).

## Win / Lose

- A player loses when their HP reaches 0.
- A player also loses when they must draw from an empty deck.

## Player Stats (PlayerProfile)

Stats come from a `PlayerProfile` resource, never hardcoded.

| Stat | Value |
|------|-------|
| Max HP | 10 at start, 25 at endgame |
| Opening hand | 5 to 8 cards |
| Max hand size | 10 (a hard cap since Nov 12: levels, equipment and boons never raise it; a dungeon rule may lower it) |

Modifiers from equipment, items, and zones apply on top of the profile values.

**Items in battle** (Rebalance Part F): an equipped item is used in your own main phase, and **each equipped item can be used
once per battle** (one charge; the rest of its charges stay for later fights). With 1 / 2 / 3 item slots (levels 1 / 10 / 20) that is at most
1 / 2 / 3 item uses per fight, which is what the encounters are tuned around (`GameState.items_used`).

## Progression (Part E)

HP, opening hand size, item slots and equipment slot unlocks all advance with
the player's level (1-30), not fixed values - see `docs/design/progression.md` for the full,
generated level-by-level table and `core/data/progression_table.gd` for the source of truth. Every
encounter grants XP and gold scaled by `DungeonMap.Difficulty` (`EncounterRewards`).

## Deck Construction

- Minimum **45** cards, adjustable by `Modifier.Kind.MIN_DECK_SIZE` (e.g. the tutorial dungeon's
  starter-deck waiver - see "Starting deck" below).
- **Copy caps** (Overnight Oct 17, `CopyCaps`, data in `data/progression/level_track.json`): never more than **3 copies**
  of any non-infrastructure card. Rarer cards start lower and level-ups raise their caps toward 3:
  Common 3; Uncommon 2 (3 at level 9); Epic 1 (2 at level 12, 3 at level 22); Legendary 1 (2 at level 18, 3 at
  level 30). These are **deck limits**: the deck builder and saved decks follow them.
  **Owning (Nov 18 evening, the owner's rule): 3 copies of every card at all times** (`CopyCaps.own_cap`). The shop sells, and packs
  and rewards give, real copies up to 3 at any level; only a 4th copy and beyond converts into Path essence (or gold for a neutral
  card). Buying a copy past the current deck limit asks first ("You can only use 1 copy of X in a deck right now. You'll be able to
  use 2 at level 12 and 3 at level 22. Buy anyway?" - `CopyCaps.buy_notice`, Buy / Cancel); the Deck Station shows "Deck 1/1 · Own 3"
  with a hover note ("2 more usable at level 22"). **Basic Infrastructure is unlimited; since Nov 18 every other Infrastructure card
  is collected like any card of its rarity.**
  Old saves: copies owned over 3 convert on load and saved decks drop the copies over the deck limit.

## Starting deck (Rebalance Part D, Oct 18 2026)

A new campaign starts with the chosen Path's own **45-card starting deck**: 19 basic Infrastructure of the Path plus 26 cards that
teach its Resource and core mechanic (`CampaignStart.STARTING_DECKS`, lists and game plans in `docs/design/starting_decks.md`) -
legal from the first turn. The 3 tutorial reward picks (one per battle, restricted to the player's own Path on the first clear)
grow it to 48. The old 42-card colorless starter is gone; `TrialOfTheHollow.deck_size_waiver()` (a `MIN_DECK_SIZE` modifier down
to 42 inside the tutorial) only remains so that an old save mid-tutorial stays legal. See `docs/design/starting_deck_and_affinity.md`
for the flow.

## Rarity

Exactly four tiers, in ascending order: **Common, Uncommon, Epic, Legendary**
(`CardEnums.Rarity`). Rarity drives vendor pricing (`CardPricing`), the vendor's graduated
unlock thresholds (`VendorData.graduated`), reward-choice weighting (`RewardGenerator`, rarer
cards appear less often except the boss's table, which skews rarer) and the card frame's rarity
gem color/shape (`CardView.Gem` - a plain circle, diamond, hexagon and four-point sparkle,
respectively, so the tier reads even without the color).

## Dungeons

- HP carries over between encounters within a dungeon.
- The player is fully healed on entering a dungeon.
- A lost duel ends the run: the hero wakes at the respawn point with full HP and the dungeon starts over from its first room. The
  cards and gold already won are kept.
- **The final boss is the exception (Nov 12).** A loss to Primm in any of his three phases offers "Fight Primm again" (the fight
  restarts from the beginning of Phase 1 with full HP and the leaders won over in the castle (Nov 21: their help is earned in the castle's ally rooms, not lent at the door); the castle's earlier rooms are not replayed) or
  "Leave the castle" (the normal rule above).
- **The Hollow Well (the Forgotten Cave, Nov 12)** is an offer, not a test: "Sacrifice a random card from your deck for the rest of this
  dungeon: heal 4 HP." The card returns when the run ends (won, lost or left). It may be declined, is closed at full HP and when the
  deck is at the minimum dungeon deck size, and can be taken once per run.
- **Fog (Nov 12):** a room's type shows one step ahead - a room is known once a room that leads to it can be reached. **Primm's Castle (Nov 21):** the whole map is known from the gate (choosing the route is the game there).
- **Late rewards (Nov 12):** every level-21+ castle fight's three reward cards include at least one Uncommon or better.

## Opening Hand: Hand Smoother (option)

When enabled (the default), the opening hand is drawn normally. If its infrastructure count is **more than
1 away** from the deck's infrastructure ratio (infrastructure count ÷ deck size × hand size), a second candidate
hand is generated and the one closer to that target is kept. The tolerance
(`GameOptions.smoother_tolerance`, default 1) is deliberately gentle: the smoother rescues
floods and screws but does not make every hand ideal.

**Infrastructure floor (Fix pass Nov 7, owner decision D6).** After the draw (and after a mulligan's redraw), the
**player's** opening hand always holds at least **two infrastructure cards**: while it has fewer, a random
non-infrastructure card goes back into the deck for a random infrastructure card from it (a hidden soft mulligan;
`GameOptions.opening_infrastructure_floor` = 2 for seat 0). Every fight, not only the tutorial.

**The foe's floor (Fable Nov 21, owner decision).** The AI's opening hand gets the same floor of **two infrastructure cards**, by the
same hidden swap on the game's own seeded RNG, after its draw and after its mulligan
(`GameOptions.foe_opening_infrastructure_floor` = 2). The exception is the tutorial: the Forgotten Cave's fights switch it off
(`FirstDuel.apply_flood_guard`), so the first foes can still stumble. (The Opening Forest has no fights.) Before Nov 21 foes never got it.

## Mulligan

Each player gets **one free mulligan**.

## Rules added Nov 21 2026 (Primm's Castle)

- **Perfect Order (the castle's dungeon rule, both players):** each player may play only one card of each type per turn: one unit,
  one spell, one trap, one wonder and one tool. Infrastructure keeps its own one-a-turn rule and is not counted. The type is used up
  when a card of it is played from hand; it frees again at the start of that player's next turn (`Modifier.Kind.ONE_CARD_PER_TYPE_PER_TURN`,
  `GameState.type_played_this_turn`). It replaces the old Perfect Order (a unit kept at most two keywords).
- **Mirrors** (only in the Gilded Pantry and the Hall of Mirrors): the first non-Infrastructure card each player plays in the duel is
  copied into the opponent's hand. **The copy's Path pips may be paid with energy of any Path** (they are added to its generic cost;
  `CardInstance.any_path_cost`).
- **A non-unit cost change** (`NON_UNIT_COST_CHANGE`, Agnes's help): changes the generic cost of the owner's spells, traps, wonders
  and tools; never below 0; Path pips are still owed.
- **An arriving unit** (`ARRIVING_UNIT`, Grandmaster Flex's help): a set token enters its owner's field, ready, at the start of the
  owner's Nth own turn, once.
- **Scripted ends** (`EncounterScripts`: `concede`, `defeat_foe`): an encounter's script may end the duel - the foe gives up when an
  objective is reached (a Captured Trainee still alive when the Sergeant's 6th turn begins; all three Spotless Statues destroyed), or
  the player loses when a deadline passes (Percival Plume's 10th turn). These are told on the fight's rule list from the start.
- **Primm opens every phase with 8 cards** (the normal opening hand is 5).
