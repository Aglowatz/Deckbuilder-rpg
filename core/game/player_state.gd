class_name PlayerState
extends RefCounted
## One player's zones and numbers. The top of the deck is the END of the array.

var index: int = 0
var player_name: String = ""
var hp: int = 0
var max_hp: int = 0
var max_hand_size: int = 10
## Overnight Nov 7-8, Part 2.6: how many times each equipped item can be used in this battle (1, or 2 with the Extra Pocket).
var item_uses_per_battle: int = 1
var opening_hand_size: int = 5
var max_traps: int = GameState.MAX_TRAPS
var modifiers: ModifierSet = ModifierSet.new()
## infrastructure count / deck size, fixed at deck construction (used by the hand smoother).
var deck_infrastructure_ratio: float = 0.0
var deck: Array[CardInstance] = []
var hand: Array[CardInstance] = []
## Units and wonders.
var field: Array[CardInstance] = []
var infrastructure: Array[CardInstance] = []
var refuse_pile: Array[CardInstance] = []
## Face-down traps.
var traps: Array[CardInstance] = []
var infrastructure_played: int = 0
var mulligan_used: bool = false
## Set when the player must lose (deck-out); resolved with HP checks.
var lost: bool = false
## New brief, Part B: whether this player has begun their first turn yet (FIRST_TURN_EXTRA_DRAW).
var has_taken_first_turn: bool = false
## New brief, Part B: non-infrastructure cards play so far this turn, and the cap (MAX_NON_INFRASTRUCTURE_CASTS_PER_TURN;
## -1 = unlimited), reset/computed alongside max_hand_size etc.
var non_infrastructure_plays_this_turn: int = 0
var non_infrastructure_play_cap: int = -1
## New brief, Part F: how many SCRIPTED_ESCALATING_SUMMON activations this player has had this
## duel - selects which stage (capped at the last) the next one summons.
var scripted_summon_count: int = 0
## Rebalance Part E: how many of their own turns this player has started (TIMED_SUMMON counts these).
var turns_taken: int = 0
## The four Resources (Iron, Red Tape, Ingredient, Garbage) are token permanents in their own zone.
var resources: Array[CardInstance] = []
## Non-unit tokens that are not resources (the Necrocrat Contract) sit in their own zone.
var tokens: Array[CardInstance] = []
## Brief 14: floating energy (from "add (R)" abilities): each entry is an Affinity.Type, or POOL_ANY for "one energy of any
## Path". It is spent before infrastructure and empties at the end of the turn.
var pool: Array[int] = []
## Nov 3-4, Part B4: the Paths of the deck this player brought (Affinity.Type as int, sorted) - what an Energy Draught may give.
var deck_paths: Array[int] = []
## Cards played so far this turn (any type), for "for each other card they've played this turn".
var cards_played_this_turn: int = 0
## Spells played this turn (the dungeon rule Processing Time taxes the first one).
var spells_played_this_turn: int = 0
## Fable Nov 21 castle (Part 5.2): the card types (CardEnums.CardType as int) played from hand this turn (ONE_CARD_PER_TYPE_PER_TURN).
var types_played_this_turn: Array[int] = []
## Dungeon rules: the Mirrors copy was made, and the Experimental keyword was handed out.
var mirrored: bool = false
var experiment_done: bool = false
## The Starter Blade's bonus (FIRST_UNIT_STAT_CHANGE) went to the first unit played this duel.
var first_unit_bonus_done: bool = false
## Processing Time (FIRST_UNIT_ENTER_EXHAUSTED) already exhausted a unit this turn.
var first_unit_exhaust_done: bool = false
## Fable Nov 21 (Part 4.3): how many cards the FIRST_DRAW_PENALTY drawback has already taken from this duel's turn draws, and whether
## FIRST_INFRASTRUCTURE_ENTER_EXHAUSTED has already exhausted an Infrastructure this duel.
var draw_penalty_used: int = 0
var first_infrastructure_exhaust_done: bool = false
## Dec 4 (Part B, Quota's Stopwatch): the duel's first Infrastructure has been played (its extra resource is given once a duel;
## `infrastructure_played` counts a turn, not a duel).
var first_infrastructure_played: bool = false
## Dec 5 (Part A6, the Tripwire Treads): how many Traps this player has set from their hand this duel (FIRST_TRAP_COST_CHANGE).
var traps_set_this_duel: int = 0
## Dec 9 night (Part B4, the First-Pick Fedora): how many cards that are not Infrastructure this player has played this duel.
var non_infrastructure_plays_this_duel: int = 0
## Nov 25 night (Part G, the wizard prisoner): the turn number on which this player's first Trap was copied (COPY_FIRST_TRAP); -1 = never.
var trap_copied_turn: int = -1
## The Shattered Gallery's Perfect Form (MIRROR_FIRST_UNIT) already copied a unit for the opponent this turn.
var unit_mirrored_this_turn: bool = false
## Dec 16 (the Pantry Mimic's Mimicry, a MIRROR_FIRST_UNIT of value `Modifier.MIRROR_ONCE_A_GAME`): a unit was already copied this game.
var unit_mirrored_this_game: bool = false
## Dec 16 night: how many units were copied this game (the Mimic copies the first two: a rule of value `Modifier.mirror_per_game(2)`).
var units_mirrored_this_game: int = 0
## Overnight Nov 7-8, Part 6.3: the first non-Infrastructure card of this turn has been played (DRAW_COPY_FIRST_PLAY).
var first_play_done_this_turn: bool = false
## Fable Nov 22 night (the Gladiator's Net): this side's ON_ENEMY_UNIT_ENTER_EFFECT has already answered an enemy unit this turn.
var enemy_enter_effect_done_this_turn: bool = false
## Overnight Oct 23 (EncounterScripts "shield"): damage to this player is absorbed by this many points first.
var shield: int = 0


const POOL_ANY: int = -1


static func find_in(zone: Array[CardInstance], uid: int) -> CardInstance:
	for card: CardInstance in zone:
		if card.uid == uid:
			return card
	return null


func find_hand(uid: int) -> CardInstance:
	return find_in(hand, uid)


func find_field(uid: int) -> CardInstance:
	return find_in(field, uid)


func find_infrastructure(uid: int) -> CardInstance:
	return find_in(infrastructure, uid)


func find_trap(uid: int) -> CardInstance:
	return find_in(traps, uid)


func find_resource(uid: int) -> CardInstance:
	return find_in(resources, uid)


## How many resources of `kind` (or Contract tokens, for Kind.CONTRACT) this player controls.
func count_resource(kind: ResourceKind.Kind) -> int:
	var total: int = 0
	for resource: CardInstance in zone_for_kind(kind):
		if resource.data.resource_kind == int(kind):
			total += 1
	return total


## The zone a kind lives in: `resources` for the four resources, `tokens` for Contract.
func zone_for_kind(kind: ResourceKind.Kind) -> Array[CardInstance]:
	return resources if ResourceKind.is_resource(kind) else tokens


func wonders() -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	for card: CardInstance in field:
		if card.data.is_wonder():
			result.append(card)
	return result


func tools() -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	for card: CardInstance in field:
		if card.data.is_tool():
			result.append(card)
	return result


func units() -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	for card: CardInstance in field:
		if card.data.is_unit():
			result.append(card)
	return result


func ready_infrastructure() -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	for infra: CardInstance in infrastructure:
		if not infra.exhausted:
			result.append(infra)
	return result


## `deep_deck` copies deck cards; otherwise the clone shares the (unmodified) deck
## instances, which is enough for one-step look-ahead. `keep_traps` = false hides set traps.
func clone(deep_deck: bool = true, keep_traps: bool = true) -> PlayerState:
	var copy: PlayerState = PlayerState.new()
	copy.index = index
	copy.player_name = player_name
	copy.hp = hp
	copy.max_hp = max_hp
	copy.max_hand_size = max_hand_size
	copy.opening_hand_size = opening_hand_size
	copy.max_traps = max_traps
	copy.modifiers = modifiers
	copy.deck_infrastructure_ratio = deck_infrastructure_ratio
	copy.infrastructure_played = infrastructure_played
	copy.mulligan_used = mulligan_used
	copy.lost = lost
	copy.has_taken_first_turn = has_taken_first_turn
	copy.non_infrastructure_plays_this_turn = non_infrastructure_plays_this_turn
	copy.non_infrastructure_play_cap = non_infrastructure_play_cap
	copy.scripted_summon_count = scripted_summon_count
	copy.turns_taken = turns_taken
	copy.pool = pool.duplicate()
	copy.deck_paths = deck_paths.duplicate()
	copy.cards_played_this_turn = cards_played_this_turn
	copy.spells_played_this_turn = spells_played_this_turn
	copy.types_played_this_turn = types_played_this_turn.duplicate()
	copy.mirrored = mirrored
	copy.experiment_done = experiment_done
	copy.first_unit_bonus_done = first_unit_bonus_done
	copy.first_unit_exhaust_done = first_unit_exhaust_done
	copy.draw_penalty_used = draw_penalty_used
	copy.first_infrastructure_exhaust_done = first_infrastructure_exhaust_done
	copy.first_infrastructure_played = first_infrastructure_played
	copy.traps_set_this_duel = traps_set_this_duel
	copy.non_infrastructure_plays_this_duel = non_infrastructure_plays_this_duel
	copy.trap_copied_turn = trap_copied_turn
	copy.unit_mirrored_this_turn = unit_mirrored_this_turn
	copy.unit_mirrored_this_game = unit_mirrored_this_game
	copy.units_mirrored_this_game = units_mirrored_this_game
	copy.first_play_done_this_turn = first_play_done_this_turn
	copy.enemy_enter_effect_done_this_turn = enemy_enter_effect_done_this_turn
	copy.shield = shield
	copy.resources = _clone_zone(resources)
	copy.tokens = _clone_zone(tokens)
	if deep_deck:
		copy.deck = _clone_zone(deck)
	else:
		copy.deck = deck.duplicate()
	copy.hand = _clone_zone(hand)
	copy.field = _clone_zone(field)
	copy.infrastructure = _clone_zone(infrastructure)
	copy.refuse_pile = refuse_pile.duplicate()
	if keep_traps:
		copy.traps = _clone_zone(traps)
	return copy


static func _clone_zone(zone: Array[CardInstance]) -> Array[CardInstance]:
	var result: Array[CardInstance] = []
	for card: CardInstance in zone:
		result.append(card.clone())
	return result
