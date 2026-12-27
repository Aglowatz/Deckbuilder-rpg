class_name CardInstance
extends RefCounted
## A concrete card in a game: static CardData plus mutable per-game state.

var uid: int = 0
var data: CardData
## The player who CONTROLS this card (the player whose zones it sits in). Changes when control is gained.
var owner: int = 0
## The player who owns the physical card: where it goes when it dies, is sent back or is shredded.
var real_owner: int = 0
var damage: int = 0
var exhausted: bool = false
## Just Arrived: entered play this turn and can't attack yet (cleared when its controller's turn starts).
var just_arrived: bool = false
## Fix pass Nov 4 (Part 1.3): on the table before the duel began (a boss's starting unit). It keeps Just Arrived through its
## controller's first turn, exactly as if it had just been played.
var placed_before_duel: bool = false
var face_down: bool = false
var activated_this_turn: bool = false
## Permanent stat changes (buffs, "gets -2/-2 permanently"...). Iron and Red Tape are temporary since the Oct 18 rebalance.
var attack_bonus: int = 0
var defense_bonus: int = 0
## Until-end-of-turn stat changes.
var temp_attack: int = 0
var temp_defense: int = 0
## Rebalance (Oct 18): stat changes that last until the start of a given player's next turn (Red Tape, Oct 19 timing: "until the
## start of the USER's next turn"): [{"atk": int, "def": int, "player": int}]. Expired by GameState._begin_turn.
var lingering: Array[Dictionary] = []
var granted_keywords: Array[CardEnums.Keyword] = []
var temp_keywords: Array[CardEnums.Keyword] = []
## Nov 18 day (Part 1.2): who gave each granted / until-end-of-turn keyword (keyword -> the source's name, "" when unknown), for the badge's hover.
var keyword_sources: Dictionary = {}
## New brief, Part B: set once on entering the field if the controller's equipment grants
## it (e.g. Hover Boots) - this unit cannot be declared as a blocker, except against an attacker with Flying (Fable Nov 22 night).
var cannot_block: bool = false
## Brief 14: how many buffs (permanent +1/+1) this unit has received.
var buffs: int = 0
## How many Wild Growth (OVERGROWTH) buffs this unit has had (Fable Nov 20: one random unit of the turn's player grows per turn; no cap).
var overgrowth_stacks: int = 0
## Brief 14: the unit this Tool is attached to (0 = not attached).
var attached_to: int = 0
## Brief 14: how many of its controller's upcoming turns this card does NOT refresh (Contract, Overexert, Food Coma...).
var skip_refresh: int = 0
## Brief 14: a card created as, or turned into, a token (Plate, token copies): it never goes to a Refuse Pile.
var token_override: bool = false
## Brief 14: base stat overrides ("its defense becomes 1"); -1 = none.
var set_defense: int = -1
var set_attack: int = -1
## Brief 14: cannot be targeted / damaged until the START of this turn number (turn counter value).
var protected_until_turn: int = 0
## Brief 14: "can't block this turn" (until end of turn).
var temp_cannot_block: bool = false
## Brief 14: abilities (by index) already used this turn ("Do this only once per turn").
var used_abilities: Array[int] = []
## Brief 14: uids this card's abilities targeted this turn ("each unit can be targeted only once per turn").
var targeted_this_turn: Array[int] = []
## Brief 14: the turn this card entered the field.
var entered_turn: int = 0
## Brief 14: for a Clause token in a deck, the player who created it.
var creator: int = -1
## Brief 14: Toxic damage was dealt to this unit (it is destroyed at the next check unless Unbreakable).
var toxic_hit: bool = false
## Dec 27 (Part B): how many times this card has entered the field. A unit that died and was brought back (Reinstate, Restless Dead) is a
## new arrival: a list of dying units made before it left must not destroy it a second time (`GameState.check_state`). Never reset.
var arrival: int = 0
## Fable Nov 21 castle (Part 5.3): a card the Mirrors rule copied into this hand - its Path pips may be paid with energy of any Path.
var any_path_cost: bool = false


func has_keyword(keyword: CardEnums.Keyword) -> bool:
	return (
		data.keywords.has(keyword)
		or granted_keywords.has(keyword)
		or temp_keywords.has(keyword)
	)


func is_token() -> bool:
	return data.is_token or token_override


## Clears all per-game state (used when a card leaves the field).
func reset() -> void:
	damage = 0
	exhausted = false
	just_arrived = false
	placed_before_duel = false
	face_down = false
	activated_this_turn = false
	attack_bonus = 0
	defense_bonus = 0
	temp_attack = 0
	temp_defense = 0
	lingering.clear()
	granted_keywords.clear()
	temp_keywords.clear()
	cannot_block = false
	buffs = 0
	attached_to = 0
	skip_refresh = 0
	token_override = false
	set_defense = -1
	set_attack = -1
	protected_until_turn = 0
	temp_cannot_block = false
	used_abilities.clear()
	targeted_this_turn.clear()
	entered_turn = 0
	creator = -1
	toxic_hit = false
	# Dec 27 (Part B): a card that leaves the field is a fresh copy in every way (these two were kept: the Wild Growth count and the
	# names of who gave which keyword)
	overgrowth_stacks = 0
	keyword_sources.clear()
	owner = real_owner


func clear_end_of_turn() -> void:
	damage = 0
	temp_attack = 0
	temp_defense = 0
	temp_keywords.clear()
	temp_cannot_block = false
	toxic_hit = false


## The attack / defense from lingering changes (all of them, or only those that expire at the start of `player`'s turn).
func lingering_attack(player: int = -1) -> int:
	var total: int = 0
	for entry: Dictionary in lingering:
		if player < 0 or int(entry["player"]) == player:
			total += int(entry["atk"])
	return total


func lingering_defense(player: int = -1) -> int:
	var total: int = 0
	for entry: Dictionary in lingering:
		if player < 0 or int(entry["player"]) == player:
			total += int(entry["def"])
	return total


## How many turn starts away the last lingering change ends, seen from `active`'s turn: 2 while the player who made it is still
## acting (the rest of this turn and the opponent's whole turn), 1 during the other player's turn (it ends when the next turn
## starts). 0 = no lingering change. The debuff badge on the unit shows this.
func lingering_turns_left(active: int) -> int:
	var most: int = 0
	for entry: Dictionary in lingering:
		most = maxi(most, 2 if int(entry["player"]) == active else 1)
	return most


## Drops the lingering changes that end at the start of `player`'s turn. Returns how many ended.
func expire_lingering(player: int) -> int:
	var kept: Array[Dictionary] = []
	for entry: Dictionary in lingering:
		if int(entry["player"]) != player:
			kept.append(entry)
	var ended: int = lingering.size() - kept.size()
	lingering = kept
	return ended


func clone() -> CardInstance:
	var copy: CardInstance = CardInstance.new()
	copy.uid = uid
	copy.data = data
	copy.owner = owner
	copy.real_owner = real_owner
	copy.damage = damage
	copy.exhausted = exhausted
	copy.any_path_cost = any_path_cost
	copy.just_arrived = just_arrived
	copy.placed_before_duel = placed_before_duel
	copy.face_down = face_down
	copy.activated_this_turn = activated_this_turn
	copy.attack_bonus = attack_bonus
	copy.defense_bonus = defense_bonus
	copy.temp_attack = temp_attack
	copy.temp_defense = temp_defense
	copy.lingering = lingering.duplicate(true)
	copy.granted_keywords = granted_keywords.duplicate()
	copy.temp_keywords = temp_keywords.duplicate()
	copy.keyword_sources = keyword_sources.duplicate()
	copy.cannot_block = cannot_block
	copy.buffs = buffs
	copy.overgrowth_stacks = overgrowth_stacks
	copy.attached_to = attached_to
	copy.skip_refresh = skip_refresh
	copy.token_override = token_override
	copy.set_defense = set_defense
	copy.set_attack = set_attack
	copy.protected_until_turn = protected_until_turn
	copy.temp_cannot_block = temp_cannot_block
	copy.used_abilities = used_abilities.duplicate()
	copy.targeted_this_turn = targeted_this_turn.duplicate()
	copy.entered_turn = entered_turn
	copy.creator = creator
	copy.toxic_hit = toxic_hit
	copy.arrival = arrival
	return copy
