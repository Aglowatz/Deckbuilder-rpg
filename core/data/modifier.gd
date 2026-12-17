class_name Modifier
extends Resource
## One entry in the unified modifier pipeline. Equipment, items, zones, dungeon effects and
## boons all produce Modifiers; the engine only ever reads a ModifierSet.

enum Kind {
	## value = flat change to max HP.
	MAX_HP,
	## value = flat change to HP at the start of a duel (may exceed max HP).
	STARTING_HP,
	## value = flat change to max hand size.
	MAX_HAND_SIZE,
	## value = flat change to opening hand size.
	OPENING_HAND_SIZE,
	## value = change to generic cost of matching non-infrastructure cards (min cost 0).
	COST_CHANGE,
	## value = attack delta, value2 = defense delta for matching units.
	STAT_CHANGE,
	## value = extra infrastructure/color types allowed in the deck.
	MAX_DECK_COLORS,
	## value = extra cards drawn in each draw step.
	EXTRA_DRAWS,
	## value = flat change to how many face-down traps may be set at once.
	MAX_TRAPS,
	## `effect` resolves for the owner when their combat phase begins.
	START_OF_COMBAT_EFFECT,
	## value = flat change to the minimum legal deck size (may be negative). Used to waive the
	## normal minimum while a starter deck is still being filled out (e.g. the tutorial dungeon).
	MIN_DECK_SIZE,
	## New brief, Part B: `effect` resolves for the owner when their turn begins (after the draw
	## step's triggers, alongside START_OF_TURN card triggers). Equipment equivalent of
	## START_OF_COMBAT_EFFECT but for the turn as a whole (e.g. Flamethrower).
	START_OF_TURN_EFFECT,
	## New brief, Part B: presence (any value) means this player always goes first, overriding the
	## normal coin flip - `GameOptions.first_player`, when explicitly set, still wins over this.
	## If both players somehow have it, falls back to the coin flip (see D-log).
	ALWAYS_FIRST,
	## New brief, Part B: value = extra cards drawn (on top of the normal turn-1 draw, which may
	## be 0 for whoever goes first) on a player's own first turn only, never again.
	FIRST_TURN_EXTRA_DRAW,
	## New brief, Part B: value = a CardEnums.Keyword ordinal granted to every unit the owner
	## controls, applied once when it enters the field (equipment doesn't change mid-duel,
	## so this doesn't need to be recomputed continuously). `color` may restrict it like
	## STAT_CHANGE; ANY_COLOR means every unit.
	GRANT_KEYWORD_TO_UNITS,
	## New brief, Part B: presence means every unit the owner controls cannot be declared as a blocker (applied once on entering the
	## field, same timing as the grant above). Fable Nov 22 night: such a unit can still block an attacker with Flying (Hover Boots).
	CANNOT_BLOCK,
	## New brief, Part B: value = the smallest cap (if several apply) on how many non-infrastructure cards
	## the owner may play in one turn. Absent (no such modifier) means unlimited.
	MAX_NON_INFRASTRUCTURE_PLAYS_PER_TURN,
	## New brief, Part B: presence means the owner sees the opponent's hand face-up in the UI.
	## Never reveals set traps - see `docs/design/open_questions.md` D91/D92.
	REVEAL_OPPONENT_HAND,
	## New brief, Part B: `effect` resolves once against every declared attacker (TargetKind
	## .ALL_ATTACKERS), right after traps, whenever an opponent declares attackers against the
	## owner - regardless of whether those attackers are blocked or connect.
	RETALIATE_ON_ATTACK,
	## New brief, Part F: a reusable scripted-encounter rule ("at the start of each of the
	## opponent's turns, summon an increasingly powerful unit") - `tokens` is the ordered
	## escalation (stage 0 first, then 1, 2, ...); once past the last stage, every further
	## activation re-summons the last (strongest) one, so the escalation never actually stops.
	## Fires once per the owner's turn, right alongside START_OF_TURN_EFFECT - see
	## `PlayerState.scripted_summon_count` and `GameState._fire_scripted_summons`.
	SCRIPTED_ESCALATING_SUMMON,
	## Brief 8, Part C: `effect` resolves for the owner at the end of each of their own turns (after the end-of-turn
	## card triggers), e.g. the Compliance Clipboard.
	END_OF_TURN_EFFECT,
	## Brief 8, Part C: `effect` resolves for the owner every time a unit enters the field under their
	## control (play or summoned), e.g. the Spotter's Barbell.
	ON_UNIT_ENTER_EFFECT,
	## Brief 8, Part C: value = extra HP gained every time the owner gains HP from a card effect or item
	## (only when some HP is gained), e.g. the Head Chef's Toque.
	HP_GAIN_BONUS,
	## Brief 8, Part C: `effect` resolves for the owner every time one of THEIR units dies, e.g. the Compost Boots.
	ON_ALLY_DEATH_EFFECT,
	## Brief 9, Part C: units of a matching `color` (ANY_COLOR = every unit) enter the field
	## exhausted (they cannot block until their controller's next ready step) - the Gainlands' "Processing
	## Time" debuff on Necrocrat units.
	ENTER_EXHAUSTED,
	## Brief 9, Part G (the Arena): `effect` resolves for the owner once, when the duel starts (after the
	## mulligans, before turn 1), e.g. the Champion's Laurels.
	START_OF_DUEL_EFFECT,
	## Part G: `effect` resolves for the owner every time THEY declare attackers (once per declaration), e.g. the
	## Crowd-Pleaser's Cape.
	ON_ATTACK_DECLARED_EFFECT,
	## Part G: `effect` resolves for the owner when an ENEMY unit enters the field; its target
	## kind TRIGGERING_CARD means that unit, e.g. the Gladiator's Net. Fable Nov 22 night: only for the FIRST enemy unit to enter each
	## turn (either player's turn; `PlayerState.enemy_enter_effect_done_this_turn`).
	ON_ENEMY_UNIT_ENTER_EFFECT,
	## Part G: `effect` resolves for the owner whenever they are dealt damage (not mere HP loss), e.g. the
	## Bloodsand Boots.
	ON_PLAYER_DAMAGED_EFFECT,
	## Part G (a rule, not gear): presence means the owner may not play unit cards (the Arena's "win without
	## playing units" puzzle).
	NO_UNIT_PLAYS,
	## Brief 10 (the Capital's Clutter debuff): `value` copies of the card in `tokens[0]` are shuffled into the owner's
	## deck at the start of every duel (junk cards).
	SHUFFLE_JUNK_INTO_DECK,
	## Brief 10 (the Capital's Restless Dead debuff): whenever one of the owner's units dies it returns from the
	## graveyard to the field with `value` percent probability (tokens never do).
	GRAVEYARD_RETURN_CHANCE,
	## Brief 10 (Primm phase 1, Standardization): while ANY player has it, every unit in the duel has base
	## attack `value` and base defense `value2` (bonuses still apply on top).
	STANDARDIZE_UNITS,
	## Brief 14: at the start of every duel the owner creates `value` resources of kind `value2` (a ResourceKind ordinal).
	STARTING_RESOURCES,
	## Brief 14: whenever the owner creates resources of kind `value2`, they create `value` extra.
	RESOURCE_BONUS,
	## Dungeon rule (Iron-less Prison): resources of kind `value` (a ResourceKind ordinal) cannot be used - their ability and costs - by either player while any player has it.
	BLOCK_RESOURCE_USE,
	## Dungeon rule (Processing Time): the owner's first spell each turn costs `value` more generic energy.
	FIRST_SPELL_COST_CHANGE,
	## Dungeon rule (Experimental): the first unit each side puts onto the field this duel gains a random keyword (presence).
	EXPERIMENTAL_KEYWORD,
	## Dungeon rule (Wild Growth). Fable Nov 20: at the start of each player's own turn ONE random unit that player controls gets +1/+1
	## for good (it was: every unit on either side, every turn, which snowballed for whoever landed units first).
	OVERGROWTH,
	## Dungeon rule (Rot): at the end of every turn every unit with exactly 1 defense is destroyed (presence).
	ROT,
	## Dungeon rule (Perfect Order): a unit counts at most `value` keywords (the cap; the smallest wins).
	KEYWORD_CAP,
	## Dungeon rule (Mirrors): the first card the owner plays each duel is copied into the opponent's hand (presence).
	MIRRORS,
	## Dungeon rule (Thin Air): units of the owner with keyword `value2` get `value` attack.
	KEYWORD_STAT_CHANGE,
	## Dungeon rule (Fresh Fish): tokens the owner creates enter with +`value` attack and +`value2` defense.
	TOKEN_STAT_CHANGE,
	## Dungeon rule (Midnight Snack): whenever the owner eats garbage they gain `value` HP.
	EAT_HP_GAIN,
	## Dungeon rule (Forgotten Harmony): multi-Path cards cost `value` generic energy more (negative = less) for the owner.
	MULTIPATH_COST_CHANGE,
	## Overnight Oct 16 (gear outside battle): value = percent added to the hero's walking speed in the overworld (Gotta-Go Galoshes).
	OVERWORLD_SPEED_PERCENT,
	## Overnight Oct 16: value = percent added to every XP gain (the Participation Trophy).
	XP_BONUS_PERCENT,
	## Overnight Oct 17 (the Starter Blade): the first unit the owner plays from hand each duel gets +`value` attack and
	## +`value2` defense permanently.
	FIRST_UNIT_STAT_CHANGE,
	## Rebalance Part E (Oct 18): every `value`-th own turn of the owner (their 2nd, 4th... for 2), `value2` copies of `tokens[0]` enter
	## under their control (an encounter rule: "every second turn a Zombie Temp clocks in"). See `GameState._fire_timed_summons`.
	TIMED_SUMMON,
	## Daytime Oct 19 (the Gainlands' softened "Processing Time"): only the FIRST unit of a matching `color` that enters the field
	## under the owner's control each turn enters exhausted. See `PlayerState.first_unit_exhaust_done`.
	FIRST_UNIT_ENTER_EXHAUSTED,
	## Oct 21 (Siphon's Containment protocol): `value` = change to the generic cost of the owner's first non-infrastructure card each turn.
	FIRST_CARD_COST_CHANGE,
	## Oct 21 (Siphon's Extraction protocol): at the start of each of the owner's turns, `value` resources of kind `value2` are created for them.
	START_OF_TURN_RESOURCES,
	## Overnight Oct 23, Part 1: carries an encounter's scripted mid-fight events (`label` = the EncounterScripts key) onto the foe's
	## seat; `GameState.add_player` starts the script's runtime from it. No effect by itself.
	ENCOUNTER_SCRIPT,
	## Fable pass Nov 1 (boss tempo, `BossTempo`): the owner's units cannot attack during the owner's first `value` turns - a boss's
	## setup window, so its gimmick is seen before it can kill (`GameState.setup_turns_left`, `CombatResolver._can_attack`).
	SETUP_TURNS,
	## Overnight Nov 4-5, Part 5 (The Shattered Gallery's "Perfect Form"): the first unit the OWNER plays from hand each turn is copied onto the
	## opponent's field as a token copy (`GameState._mirror_first_unit`). Presence; added last so saved kinds keep their numbers.
	MIRROR_FIRST_UNIT,
	## Overnight Nov 7-8, Part 2.6 (Extra Pocket): value = extra uses of each equipped item per battle (Nov 26 day: only the first use in a fight spends a charge; a last copy stays for the second).
	ITEM_USES_PER_BATTLE,
	## Overnight Nov 7-8, Part 6.3 (the Cardsharp's prize): once each turn, when the owner plays their first non-Infrastructure card, they draw
	## a copy of that card from their deck if one is there (`GameState._echo_first_play`). Presence.
	DRAW_COPY_FIRST_PLAY,
	## Fable pass Nov 10 (Part 5, the Hall Pass Slippers): outside battle, the world's hazards do no HP damage - roamer bumps (the meatball,
	## the Tidy-Bots), the Capital's rifts, the gravy and soup, the Dump's pits and the Gainlands' falls (`ZoneRun.world_damage`). Battles and
	## story damage are untouched. Presence; added last so saved kinds keep their numbers.
	WORLD_IMMUNITY,
	## Fable Nov 19 (Part 5.2): at the start of every duel `value` copies of the token in `tokens[0]` enter the owner's field (ready to
	## block, never able to attack on the first turn like any unit that just arrived). A dungeon drawback puts it on the enemy's side:
	## "the enemy starts with an extra unit".
	STARTING_UNITS,
	## Fable Nov 21 (Part 4.3, a dungeon drawback): the owner draws `value` cards fewer the first time they would draw for their turn
	## in a duel ("you skip your first card draw"). See `GameState` (start of turn) and `PlayerState.draw_penalty_used`.
	FIRST_DRAW_PENALTY,
	## Fable Nov 21 (Part 4.3, a dungeon drawback): the first Infrastructure the owner plays in a duel enters exhausted (one energy
	## short on that turn). Presence. See `GameState.play_infrastructure` and `PlayerState.first_infrastructure_exhaust_done`.
	FIRST_INFRASTRUCTURE_ENTER_EXHAUSTED,
	## Fable Nov 21 castle (Part 5.2, the castle's "Perfect Order"): the owner may play at most ONE card of each type a turn (one unit,
	## one spell, one trap, one wonder, one tool; Infrastructure keeps its own one-a-turn rule). Presence. See `GameState.can_play_card`
	## and `PlayerState.types_played_this_turn`.
	ONE_CARD_PER_TYPE_PER_TURN,
	## Fable Nov 21 castle (Part 3, Agnes's appeal): value = change to the generic cost of the owner's non-unit, non-Infrastructure cards.
	NON_UNIT_COST_CHANGE,
	## Fable Nov 21 castle (Part 3, Grandmaster Flex joins the fight): the token in `tokens[0]` enters the owner's field, ready, at the
	## start of the owner's `value`-th own turn - once. See `GameState._fire_timed_summons`.
	ARRIVING_UNIT,
	## Nov 25 night (Part D, a Silver Reserve boon; Part E, a postgame foe's head start): at the start of every duel `value` Infrastructure
	## cards from the owner's deck go straight into play, ready (`GameState._put_infrastructure_from_deck`). Added last so saved kinds keep
	## their numbers.
	STARTING_INFRASTRUCTURE,
	## Nov 25 night (Part G, the dungeon curses "no tools / no spells / no traps"): the owner may not play cards of CardEnums.CardType
	## `value` (presence per type). See `GameState.can_play_card`.
	BANNED_CARD_TYPE,
	## Nov 25 night (Part G, the boon NPC "the wizard prisoner"): the first Trap the owner sets each turn is set twice (a copy of it is set
	## too, while there is room). See `GameState._echo_first_trap`.
	COPY_FIRST_TRAP,
	## Nov 26 night (Part A2, Octavia's deck-building puzzles: the bouncers, the ponies, the critters): presence means the owner's units block
	## every attacker they legally can, every time (`AIPlayer.choose_blocks` assigns them greedily: a blocker that survives first, else the
	## sturdiest). It makes a puzzle wall a wall, and the same wall every attempt. Added last so saved kinds keep their numbers.
	ALWAYS_BLOCK,
	## Nov 29 (Octavia's puzzle table 5, "All In"): at the start of each of the owner's turns, `value` non-Infrastructure cards the OTHER
	## player has in play are destroyed, one at a time, each named by a fixed shuffle (`HousePick`; value2 = its seed): the same turn and
	## the same number of cards always lose the same place, so a puzzle plays the same way every time. Added last so saved kinds keep
	## their numbers.
	HOUSE_PICK_DESTROY,
	## Dec 3 sleeves (Part 0, the Fair-Play Badge): the owner draws `value` extra cards at the start of their own `value2`-th turn of a
	## duel, once ("draw an extra card on your third turn"). See `GameState` (start of turn). Added last so saved kinds keep their numbers.
	NTH_TURN_EXTRA_DRAW,
	## Dec 3 sleeves (Part 0, the Dealer's Visor): presence means the owner may look at the top card of their own deck at any time
	## (`GameState.sees_top_card`, `GameState.top_card_seen`; the battle screen shows it face up beside the draw pile). It changes no
	## rule of the game, only what the owner knows. Added last so saved kinds keep their numbers.
	SEE_TOP_CARD,
	## Dec 4 (Part B, Quota's Stopwatch): the FIRST Infrastructure the owner plays in a duel gives `value` extra of each resource it
	## creates as it enters (one more Iron from a Powerhouse...). Once per duel; an Infrastructure that creates nothing gives nothing.
	## See `GameState.play_infrastructure`. Added last so saved kinds keep their numbers.
	FIRST_INFRASTRUCTURE_EXTRA_RESOURCE,
	## Dec 5 (Part A6, the Tripwire Treads): value = change to the generic cost of the FIRST Trap the owner sets in a duel (min cost
	## 0). Once per duel (`PlayerState.traps_set_this_duel`). Added last so saved kinds keep their numbers.
	FIRST_TRAP_COST_CHANGE,
	## Dec 5 (Part A6, the Snapback Sneakers): `effect` resolves for the owner every time one of THEIR set traps springs (as it
	## is turned face up, before its own effect). A trap that is destroyed or discarded unsprung does not count. Added last.
	ON_TRAP_SPRUNG_EFFECT,
	## Dec 9 night (Part B4, the First-Pick Fedora): value = change to the generic cost of the FIRST card that is not
	## Infrastructure the owner plays in a duel (min cost 0). Once per duel (`PlayerState.non_infrastructure_plays_this_duel`).
	## Added last so saved kinds keep their numbers.
	FIRST_CARD_OF_DUEL_COST_CHANGE,
	## Dec 13 (Part B, the Warden's Path trials): the owner may play only cards that are on Path `value` (an Affinity.Type): units,
	## spells, traps, tools, wonders and Infrastructure alike. A multi-Path card that includes the Path counts; a card with no Path
	## does not. See `GameState.path_barred`, `can_play_card`, `can_play_infrastructure`, `why_not_playable`. Added last so saved
	## kinds keep their numbers.
	ONLY_PATH_PLAYS,
}

## `color` value meaning "matches every card".
const ANY_COLOR: int = -1
## Dec 16: a MIRROR_FIRST_UNIT rule of this value copies only the first unit of the whole game (the Pantry Mimic); below it, the first each turn.
const MIRROR_ONCE_A_GAME: int = 2


## Dec 16 night: the value of a MIRROR_FIRST_UNIT rule that copies the first `copies` units of the whole game (1 = MIRROR_ONCE_A_GAME).
static func mirror_per_game(copies: int) -> int:
	return MIRROR_ONCE_A_GAME - 1 + maxi(1, copies)


## How many units a MIRROR_FIRST_UNIT rule of this value copies in a game; 0 = no limit by game (the first of each turn).
static func mirror_copies_per_game(value: int) -> int:
	return 0 if value < MIRROR_ONCE_A_GAME else value - MIRROR_ONCE_A_GAME + 1

@export var kind: Kind = Kind.MAX_HP
@export var value: int = 0
@export var value2: int = 0
## An Affinity.Type value, or ANY_COLOR.
@export var color: int = ANY_COLOR
@export var effect: EffectData
@export var label: String = ""
## New brief, Part F: SCRIPTED_ESCALATING_SUMMON's ordered token stages.
@export var tokens: Array[CardData] = []
## Fable Nov 20: a STAT_CHANGE that leaves tokens alone (Clipwell's Topiaries enter at their printed size).
@export var skip_tokens: bool = false
## Dec 4 (Part C6): the id of a card a STAT_CHANGE passes by (the Lab's Enhanced Specimens and its 0/4 Blast Doors). A plain
## string, so a saved modifier that has none writes nothing.
@export var skip_id: String = ""


func matches_color(card_color: Affinity.Type) -> bool:
	return color == ANY_COLOR or color == int(card_color)


## Whether this modifier applies to `card`: a multi-Path card is on both its Paths, so it receives every
## modifier (buff or debuff) aimed at either of them.
func matches_card(card: CardData) -> bool:
	if color == ANY_COLOR:
		return true
	if color == int(Affinity.Type.NEUTRAL):
		return card.paths().is_empty()  # Oct 29: a Colorless-only modifier (the Wicked Dagger, the Solid Plate) matches cards on no Path
	return card.is_on_path(color as Affinity.Type)
